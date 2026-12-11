# IconCompose.ps1 - compose atlas rows from source renders, unify rim profile and lighting.
# ASCII only, PS 5.1. Dot-source after DdsTools.ps1 (auto-loaded from the same folder).
# Row geometry: armory_bigicons.dds = 651 x 5742, 18 rows x 319px, mips 13.

Add-Type -AssemblyName System.Drawing
$iconDdsTools = Join-Path $PSScriptRoot 'DdsTools.ps1'
if (Test-Path $iconDdsTools) { . $iconDdsTools }

Add-Type -ReferencedAssemblies System.Drawing -TypeDefinition @'
using System;
using System.Drawing;
using System.Drawing.Imaging;
using System.Collections.Generic;
using System.Runtime.InteropServices;

public static class CnIcon
{
    static byte Clamp(double v)
    {
        if (v < 0) return 0;
        if (v > 255) return 255;
        return (byte)Math.Round(v);
    }

    static int Mx(byte[] a, int p)
    {
        int o = p * 4;
        int m = a[o];
        if (a[o + 1] > m) m = a[o + 1];
        if (a[o + 2] > m) m = a[o + 2];
        return m;
    }

    // Render on pure black background -> one atlas row: edge flood fill, enclosed black holes,
    // alpha weighted contain fit, optional linear levels on the body.
    public static byte[] Build(string pngPath, int outW, int outH, int maxW, int maxH, double gain, double offset)
    {
        byte[] src;
        int w, h;
        using (Bitmap bmp = new Bitmap(pngPath))
        {
            w = bmp.Width; h = bmp.Height;
            BitmapData bd = bmp.LockBits(new Rectangle(0, 0, w, h), ImageLockMode.ReadOnly, PixelFormat.Format32bppArgb);
            src = new byte[w * h * 4];
            Marshal.Copy(bd.Scan0, src, 0, src.Length);
            bmp.UnlockBits(bd);
        }
        int n = w * h;
        byte[] bg = new byte[n];
        Queue<int> q = new Queue<int>();
        for (int x = 0; x < w; x++)
        {
            for (int yy = 0; yy < 2; yy++)
            {
                int p = yy == 0 ? x : (h - 1) * w + x;
                if (bg[p] == 0 && Mx(src, p) <= 20) { bg[p] = 1; q.Enqueue(p); }
            }
        }
        for (int y = 0; y < h; y++)
        {
            for (int xx = 0; xx < 2; xx++)
            {
                int p = y * w + (xx == 0 ? 0 : w - 1);
                if (bg[p] == 0 && Mx(src, p) <= 20) { bg[p] = 1; q.Enqueue(p); }
            }
        }
        while (q.Count > 0)
        {
            int p = q.Dequeue();
            int px = p % w, py = p / w;
            if (px > 0) { int t = p - 1; if (bg[t] == 0 && Mx(src, t) <= 20) { bg[t] = 1; q.Enqueue(t); } }
            if (px < w - 1) { int t = p + 1; if (bg[t] == 0 && Mx(src, t) <= 20) { bg[t] = 1; q.Enqueue(t); } }
            if (py > 0) { int t = p - w; if (bg[t] == 0 && Mx(src, t) <= 20) { bg[t] = 1; q.Enqueue(t); } }
            if (py < h - 1) { int t = p + w; if (bg[t] == 0 && Mx(src, t) <= 20) { bg[t] = 1; q.Enqueue(t); } }
        }
        bool[] vis = new bool[n];
        for (int p = 0; p < n; p++)
        {
            if (bg[p] == 1 || vis[p] || Mx(src, p) > 12) continue;
            List<int> blob = new List<int>();
            Queue<int> bq = new Queue<int>();
            bq.Enqueue(p); vis[p] = true;
            while (bq.Count > 0)
            {
                int c = bq.Dequeue();
                blob.Add(c);
                int cx = c % w, cy = c / w;
                if (cx > 0) { int t = c - 1; if (!vis[t] && bg[t] == 0 && Mx(src, t) <= 12) { vis[t] = true; bq.Enqueue(t); } }
                if (cx < w - 1) { int t = c + 1; if (!vis[t] && bg[t] == 0 && Mx(src, t) <= 12) { vis[t] = true; bq.Enqueue(t); } }
                if (cy > 0) { int t = c - w; if (!vis[t] && bg[t] == 0 && Mx(src, t) <= 12) { vis[t] = true; bq.Enqueue(t); } }
                if (cy < h - 1) { int t = c + w; if (!vis[t] && bg[t] == 0 && Mx(src, t) <= 12) { vis[t] = true; bq.Enqueue(t); } }
            }
            if (blob.Count >= 64) { for (int i = 0; i < blob.Count; i++) bg[blob[i]] = 1; }
        }
        int minX = w, maxX = -1, minY = h, maxY = -1;
        for (int y = 0; y < h; y++)
        {
            for (int x = 0; x < w; x++)
            {
                if (bg[y * w + x] == 0)
                {
                    if (x < minX) minX = x;
                    if (x > maxX) maxX = x;
                    if (y < minY) minY = y;
                    if (y > maxY) maxY = y;
                }
            }
        }
        byte[] dst = new byte[outW * outH * 4];
        if (maxX < 0) return dst;
        int bw = maxX - minX + 1, bh = maxY - minY + 1;
        double sc = Math.Min((double)maxW / bw, (double)maxH / bh);
        int tw = (int)Math.Round(bw * sc), th = (int)Math.Round(bh * sc);
        int ox = (outW - tw) / 2, oy = (outH - th) / 2;
        for (int ty = 0; ty < th; ty++)
        {
            for (int tx = 0; tx < tw; tx++)
            {
                double sxf = minX + (tx + 0.5) / sc - 0.5;
                double syf = minY + (ty + 0.5) / sc - 0.5;
                int x0 = (int)Math.Floor(sxf), y0 = (int)Math.Floor(syf);
                double fx = sxf - x0, fy = syf - y0;
                double w00 = (1 - fx) * (1 - fy), w10 = fx * (1 - fy), w01 = (1 - fx) * fy, w11 = fx * fy;
                double sa = 0, sr = 0, sg = 0, sb = 0, aw = 0;
                for (int k = 0; k < 4; k++)
                {
                    int sx = x0 + (k == 1 || k == 3 ? 1 : 0);
                    int sy = y0 + (k >= 2 ? 1 : 0);
                    double ww = k == 0 ? w00 : (k == 1 ? w10 : (k == 2 ? w01 : w11));
                    if (sx < 0) sx = 0;
                    if (sx > w - 1) sx = w - 1;
                    if (sy < 0) sy = 0;
                    if (sy > h - 1) sy = h - 1;
                    int sp = sy * w + sx;
                    double al = bg[sp] == 1 ? 0.0 : 1.0;
                    sa += al * ww;
                    double k2 = al * ww;
                    sr += src[sp * 4 + 2] * k2;
                    sg += src[sp * 4 + 1] * k2;
                    sb += src[sp * 4] * k2;
                    aw += k2;
                }
                int dx = ox + tx, dy = oy + ty;
                if (dx < 0 || dx >= outW || dy < 0 || dy >= outH) continue;
                int dp = (dy * outW + dx) * 4;
                if (sa <= 0.0001) continue;
                dst[dp + 3] = Clamp(sa * 255.0);
                if (aw > 0.0001)
                {
                    dst[dp + 2] = Clamp(sr / aw);
                    dst[dp + 1] = Clamp(sg / aw);
                    dst[dp] = Clamp(sb / aw);
                }
            }
        }
        byte[] lut = new byte[256];
        for (int i = 0; i < 256; i++) lut[i] = Clamp(i * gain + offset);
        for (int p = 0; p < outW * outH; p++)
        {
            int o = p * 4;
            if (dst[o + 3] <= 200) continue;
            dst[o] = lut[dst[o]];
            dst[o + 1] = lut[dst[o + 1]];
            dst[o + 2] = lut[dst[o + 2]];
        }
        return dst;
    }

    // Rim = measured original profile: d1 translucent edge, d2 bright cyan line, d3 inner tint.
    public static string Rim(byte[] img, int W, int rowH, int row, int[] alphas, int[] c1, double w1,
        int[] c2, double w2, double w2bright, int[] c3, double w3)
    {
        int n = W * rowH;
        int off = row * rowH * W * 4;
        int[] d = new int[n];
        for (int i = 0; i < n; i++) d[i] = img[off + i * 4 + 3] > 16 ? 9999 : 0;
        for (int it = 0; it < 4; it++)
        {
            for (int y = 0; y < rowH; y++)
            {
                for (int x = 0; x < W; x++)
                {
                    int p = y * W + x;
                    if (d[p] == 0) continue;
                    int m = 9999;
                    if (x > 0 && d[p - 1] < m) m = d[p - 1];
                    if (x < W - 1 && d[p + 1] < m) m = d[p + 1];
                    if (y > 0 && d[p - W] < m) m = d[p - W];
                    if (y < rowH - 1 && d[p + W] < m) m = d[p + W];
                    if (m + 1 < d[p]) d[p] = m + 1;
                }
            }
        }
        int n1 = 0, n2 = 0, n3 = 0;
        for (int y = 0; y < rowH; y++)
        {
            for (int x = 0; x < W; x++)
            {
                int p = y * W + x;
                int dd = d[p];
                if (dd < 1 || dd > 3) continue;
                int o = off + p * 4;
                int vr = img[o + 2], vg = img[o + 1], vb = img[o];
                int mx = vr > vg ? (vr > vb ? vr : vb) : (vg > vb ? vg : vb);
                double wgt;
                int tr, tg, tb;
                if (dd == 1) { wgt = w1; img[o + 3] = (byte)alphas[0]; tr = c1[0]; tg = c1[1]; tb = c1[2]; n1++; }
                else if (dd == 2) { wgt = mx > 150 ? w2bright : w2; img[o + 3] = (byte)alphas[1]; tr = c2[0]; tg = c2[1]; tb = c2[2]; n2++; }
                else { wgt = w3; img[o + 3] = (byte)alphas[2]; tr = c3[0]; tg = c3[1]; tb = c3[2]; n3++; }
                img[o + 2] = Clamp(vr * (1 - wgt) + tr * wgt);
                img[o + 1] = Clamp(vg * (1 - wgt) + tg * wgt);
                img[o] = Clamp(vb * (1 - wgt) + tb * wgt);
            }
        }
        return "rim d1=" + n1 + " d2=" + n2 + " d3=" + n3;
    }

    // Pull body G-R and B-R toward the target so rows share one lighting cast.
    public static string Hue(byte[] img, int W, int rowH, int row, double targetGR, double targetBR, double wgt, double guard)
    {
        int off = row * rowH * W * 4;
        int cnt = 0;
        for (int p = 0; p < W * rowH; p++)
        {
            int o = off + p * 4;
            if (img[o + 3] <= 200) continue;
            double r = img[o + 2], g = img[o + 1], b = img[o];
            double gr = g - r, br = b - r;
            bool ch = false;
            if (Math.Abs(gr - targetGR) > guard) { g += (targetGR - gr) * wgt; ch = true; }
            if (Math.Abs(br - targetBR) > guard) { b += (targetBR - br) * wgt; ch = true; }
            if (!ch) continue;
            img[o + 2] = Clamp(r);
            img[o + 1] = Clamp(g);
            img[o] = Clamp(b);
            cnt++;
        }
        return "hue=" + cnt;
    }

    // Linear levels on the body only (alpha > 200). Prefer this over gamma: gamma lifts
    // the dark end and washes the row out.
    public static string Levels(byte[] img, int W, int rowH, int row, double gain, double offset)
    {
        int off = row * rowH * W * 4;
        byte[] lut = new byte[256];
        for (int i = 0; i < 256; i++) lut[i] = Clamp(i * gain + offset);
        for (int p = 0; p < W * rowH; p++)
        {
            int o = off + p * 4;
            if (img[o + 3] <= 200) continue;
            img[o] = lut[img[o]];
            img[o + 1] = lut[img[o + 1]];
            img[o + 2] = lut[img[o + 2]];
        }
        return "levels gain=" + gain + " offset=" + offset;
    }

    public static void CopyRow(byte[] dst, byte[] src, int W, int rowH, int dstRow, int srcRow)
    {
        Array.Copy(src, srcRow * rowH * W * 4, dst, dstRow * rowH * W * 4, rowH * W * 4);
    }

    // Acceptance metrics. Original rows: semi/perim 1.0-2.0, rim ~(74,105,109), G-R ~16, B-R ~16.
    public static string Profile(byte[] img, int W, int rowH, int row)
    {
        int off = row * rowH * W * 4;
        int perim = 0, semi = 0, rimN = 0;
        double rimR = 0, rimG = 0, rimB = 0;
        double bR = 0, bG = 0, bB = 0;
        int bN = 0;
        List<int> lums = new List<int>();
        for (int y = 0; y < rowH; y++)
        {
            for (int x = 0; x < W; x++)
            {
                int i = off + (y * W + x) * 4;
                int vb = img[i], vg = img[i + 1], vr = img[i + 2], va = img[i + 3];
                if (va > 16)
                {
                    bool edge = false;
                    if (x == 0 || x == W - 1 || y == 0 || y == rowH - 1) edge = true;
                    else if (img[i - 4 + 3] <= 16 || img[i + 4 + 3] <= 16 || img[i - W * 4 + 3] <= 16 || img[i + W * 4 + 3] <= 16) edge = true;
                    if (edge) perim++;
                }
                if (va > 8 && va <= 250)
                {
                    semi++;
                    if (vb - vr >= 10) { rimN++; rimR += vr; rimG += vg; rimB += vb; }
                }
                if (va > 250)
                {
                    bR += vr; bG += vg; bB += vb; bN++;
                    lums.Add((int)(0.299 * vr + 0.587 * vg + 0.114 * vb));
                }
            }
        }
        if (bN == 0) return "r" + row + " empty";
        int[] arr = lums.ToArray();
        Array.Sort(arr);
        int p10 = arr[(int)(arr.Length * 0.1)], p50 = arr[(int)(arr.Length * 0.5)], p90 = arr[(int)(arr.Length * 0.9)];
        double ratio = perim > 0 ? (double)semi / perim : 0;
        string rim = rimN > 0 ? String.Format("({0:F0},{1:F0},{2:F0})", rimR / rimN, rimG / rimN, rimB / rimN) : "n/a";
        double mr = bR / bN, mg = bG / bN, mb = bB / bN;
        return String.Format("r{0} perim={1} semi={2} ratio={3:F2} rim={4} body=({5:F0},{6:F0},{7:F0}) gr={8:F0} br={9:F0} P={10}/{11}/{12}",
            row, perim, semi, ratio, rim, mr, mg, mb, mg - mr, mb - mr, p10, p50, p90);
    }
}
'@

# Measured from vanilla rows r1/r2/r7 of armory_bigicons.dds.
$script:IconRimProfile = @{
    Alphas   = @(82, 245, 255)
    Edge     = @(56, 80, 82)
    Line     = @(146, 205, 213)
    Inner    = @(107, 140, 148)
    W1       = 0.50
    W2       = 0.70
    W2Bright = 0.55
    W3       = 0.30
}

function Read-IconAtlas
{
    param([Parameter(Mandatory)][string]$Path)
    $info = [CnDds]::Info($Path)
    $raw = [System.IO.File]::ReadAllBytes($Path)
    $hdr = New-Object byte[] 128
    [System.Array]::Copy($raw, 0, $hdr, 0, 128)
    return @{ Info = $info; Header = $hdr; Buffer = [CnDds]::ImagePlane($Path) }
}

function Write-IconAtlas
{
    param($Atlas, [Parameter(Mandatory)][string]$Path)
    $i = $Atlas.Info
    [CnDds]::WriteFile($Path, $Atlas.Header, $i.Width, $i.Height, $Atlas.Buffer, ($i.MipCount -gt 1))
    $after = [CnDds]::Info($Path)
    $expect = 128 + [long]$after.ImageBytes + [CnDds]::ChainBytes($after.Width, $after.Height)
    return ("len={0} expect={1} mips={2} md5={3}" -f $after.FileLength, $expect, $after.MipCount, [CnDds]::Md5File($Path))
}

function Compose-IconRow
{
    param(
        [Parameter(Mandatory)][string]$Png,
        [Parameter(Mandatory)][string]$Target,
        [Parameter(Mandatory)][int]$Row,
        [int]$RowHeight = 319,
        [int]$MaxWidth = 480,
        [int]$MaxHeight = 300,
        [double]$Gain = 1.0,
        [double]$Offset = 0.0,
        [double]$LevelsGain = 1.0,
        [double]$LevelsOffset = 0.0,
        [double]$TargetGR = 16.0,
        [double]$TargetBR = 16.0,
        [switch]$SkipRim
    )
    $atlas = Read-IconAtlas -Path $Target
    $W = [int]$atlas.Info.Width
    $buf = [CnIcon]::Build($Png, $W, $RowHeight, $MaxWidth, $MaxHeight, $Gain, $Offset)
    [System.Array]::Copy($buf, 0, $atlas.Buffer, $Row * $RowHeight * $W * 4, $W * $RowHeight * 4)
    $out = @()
    $out += [CnIcon]::Levels($atlas.Buffer, $W, $RowHeight, $Row, $LevelsGain, $LevelsOffset)
    $out += [CnIcon]::Hue($atlas.Buffer, $W, $RowHeight, $Row, $TargetGR, $TargetBR, 0.5, 5.0)
    if (-not $SkipRim)
    {
        $p = $script:IconRimProfile
        $out += [CnIcon]::Rim($atlas.Buffer, $W, $RowHeight, $Row, $p.Alphas, $p.Edge, $p.W1, $p.Line, $p.W2, $p.W2Bright, $p.Inner, $p.W3)
    }
    $save = Write-IconAtlas -Atlas $atlas -Path $Target
    return ("row {0}: {1} | {2}" -f $Row, ($out -join ' '), $save)
}

function Unify-IconRow
{
    param(
        [Parameter(Mandatory)][string]$Target,
        [Parameter(Mandatory)][string]$Baseline,
        [Parameter(Mandatory)][int[]]$Rows,
        [int]$RowHeight = 319,
        [hashtable]$Levels = @{},
        [double]$TargetGR = 16.0,
        [double]$TargetBR = 16.0,
        [switch]$SkipRim
    )
    $atlas = Read-IconAtlas -Path $Target
    $base = Read-IconAtlas -Path $Baseline
    $W = [int]$atlas.Info.Width
    $out = @()
    foreach ($r in $Rows)
    {
        [CnIcon]::CopyRow($atlas.Buffer, $base.Buffer, $W, $RowHeight, $r, $r)
        $lg = 1.0; $lo = 0.0
        if ($Levels.ContainsKey($r)) { $lg = [double]$Levels[$r][0]; $lo = [double]$Levels[$r][1] }
        $out += ("r{0} " -f $r) + [CnIcon]::Levels($atlas.Buffer, $W, $RowHeight, $r, $lg, $lo)
        $out += [CnIcon]::Hue($atlas.Buffer, $W, $RowHeight, $r, $TargetGR, $TargetBR, 0.5, 5.0)
        if (-not $SkipRim)
        {
            $p = $script:IconRimProfile
            $out += [CnIcon]::Rim($atlas.Buffer, $W, $RowHeight, $r, $p.Alphas, $p.Edge, $p.W1, $p.Line, $p.W2, $p.W2Bright, $p.Inner, $p.W3)
        }
    }
    $save = Write-IconAtlas -Atlas $atlas -Path $Target
    return (($out -join ' | ') + " | " + $save)
}

function Measure-IconRow
{
    param(
        [Parameter(Mandatory)][string]$Target,
        [Parameter(Mandatory)][int[]]$Rows,
        [int]$RowHeight = 319
    )
    $atlas = Read-IconAtlas -Path $Target
    $W = [int]$atlas.Info.Width
    foreach ($r in $Rows) { [CnIcon]::Profile($atlas.Buffer, $W, $RowHeight, $r) }
}
