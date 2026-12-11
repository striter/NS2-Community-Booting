# CNBalance UI texture toolchain - direct DDS atlas editing.
# Pure ASCII, Windows PowerShell 5.1 compatible. No PSD/PNG masters involved.
#
#   . "<project root (NS2-Community-Booting)\.qoder\skills\cnbalance-ui-texture\scripts\DdsTools.ps1>"
#
# All writers patch the volume header in place and rebuild the mip chain from
# scratch, so "chain length = file length - 128" always holds afterwards.

if (-not ('CnDds' -as [type])) {
Add-Type -ReferencedAssemblies System.Drawing -TypeDefinition @'
using System;
using System.IO;
using System.Text;
using System.Drawing;
using System.Drawing.Imaging;
using System.Drawing.Drawing2D;
using System.Runtime.InteropServices;
using System.Security.Cryptography;

public class DdsInfo
{
    public int Width;
    public int Height;
    public int MipCount;
    public int Pitch;
    public int FileLength;
    public int ImageBytes;
    public int ChainBytes;
    public uint Flags;
    public uint Caps;
    public uint Caps2;
    public uint PfFlags;
    public int BitCount;
    public string FourCC;
}

public static class CnDds
{
    public const int Hdr = 128;

    static int I32(byte[] b, int o) { return BitConverter.ToInt32(b, o); }
    static uint U32(byte[] b, int o) { return BitConverter.ToUInt32(b, o); }
    static void SetI32(byte[] b, int o, int v) { Buffer.BlockCopy(BitConverter.GetBytes(v), 0, b, o, 4); }
    static void SetU32(byte[] b, int o, uint v) { Buffer.BlockCopy(BitConverter.GetBytes(v), 0, b, o, 4); }

    public static string Hex(byte[] h)
    {
        StringBuilder sb = new StringBuilder(h.Length * 2);
        for (int i = 0; i < h.Length; i++) sb.Append(h[i].ToString("x2"));
        return sb.ToString();
    }

    public static string Md5File(string p)
    {
        using (MD5 m = MD5.Create())
        using (FileStream fs = new FileStream(p, FileMode.Open, FileAccess.Read, FileShare.Read))
            return Hex(m.ComputeHash(fs));
    }

    public static byte[] ReadAll(string p)
    {
        byte[] b = File.ReadAllBytes(p);
        if (b.Length < Hdr + 4 || b[0] != (byte)'D' || b[1] != (byte)'D' || b[2] != (byte)'S' || b[3] != (byte)' ')
            throw new Exception("not a DDS file: " + p);
        return b;
    }

    public static DdsInfo Info(string p)
    {
        byte[] b = ReadAll(p);
        DdsInfo i = new DdsInfo();
        i.Flags = U32(b, 8);
        i.Height = I32(b, 12);
        i.Width = I32(b, 16);
        i.Pitch = I32(b, 20);
        i.MipCount = I32(b, 28);
        i.PfFlags = U32(b, 80);
        i.FourCC = Encoding.ASCII.GetString(b, 84, 4).TrimEnd('\0');
        i.BitCount = I32(b, 88);
        i.Caps = U32(b, 108);
        i.Caps2 = U32(b, 112);
        i.FileLength = b.Length;
        i.ImageBytes = i.Width * i.Height * 4;
        i.ChainBytes = b.Length - Hdr - i.ImageBytes;
        return i;
    }

    public static byte[] ImagePlane(string p)
    {
        byte[] b = ReadAll(p);
        int w = I32(b, 16);
        int h = I32(b, 12);
        long n = (long)w * h * 4;
        if (b.Length < Hdr + n) throw new Exception("truncated image plane: " + p);
        byte[] img = new byte[n];
        Buffer.BlockCopy(b, Hdr, img, 0, (int)n);
        return img;
    }

    public static int FullMipCount(int w, int h)
    {
        int n = 1;
        while (w > 1 || h > 1) { w = Math.Max(1, w >> 1); h = Math.Max(1, h >> 1); n++; }
        return n;
    }

    public static long ChainBytes(int w, int h)
    {
        long n = 0;
        while (w > 1 || h > 1) { w = Math.Max(1, w >> 1); h = Math.Max(1, h >> 1); n += (long)w * h * 4; }
        return n;
    }

    // 2x2 box filter, alpha-weighted so transparent pixels do not bleed black edges.
    static byte[] Down(byte[] s, int w, int h, int nw, int nh)
    {
        byte[] d = new byte[nw * nh * 4];
        for (int y = 0; y < nh; y++)
        {
            int y0 = y * 2;
            int y1 = Math.Min(h - 1, y0 + 1);
            for (int x = 0; x < nw; x++)
            {
                int x0 = x * 2;
                int x1 = Math.Min(w - 1, x0 + 1);
                int i0 = (y0 * w + x0) * 4;
                int i1 = (y0 * w + x1) * 4;
                int i2 = (y1 * w + x0) * 4;
                int i3 = (y1 * w + x1) * 4;
                int a0 = s[i0 + 3], a1 = s[i1 + 3], a2 = s[i2 + 3], a3 = s[i3 + 3];
                int a = a0 + a1 + a2 + a3;
                int o = (y * nw + x) * 4;
                if (a == 0) { d[o] = 0; d[o + 1] = 0; d[o + 2] = 0; d[o + 3] = 0; continue; }
                int sr = s[i0] * a0 + s[i1] * a1 + s[i2] * a2 + s[i3] * a3;
                int sg = s[i0 + 1] * a0 + s[i1 + 1] * a1 + s[i2 + 1] * a2 + s[i3 + 1] * a3;
                int sb = s[i0 + 2] * a0 + s[i1 + 2] * a1 + s[i2 + 2] * a2 + s[i3 + 2] * a3;
                d[o]     = (byte)((sr + (a >> 1)) / a);
                d[o + 1] = (byte)((sg + (a >> 1)) / a);
                d[o + 2] = (byte)((sb + (a >> 1)) / a);
                d[o + 3] = (byte)((a + 2) >> 2);
            }
        }
        return d;
    }

    // Rewrite the whole file: header + image plane + optional full mip chain.
    public static void WriteFile(string p, byte[] hdr, int w, int h, byte[] img, bool withChain)
    {
        int mips = withChain ? FullMipCount(w, h) : 0;
        byte[] hd = (byte[])hdr.Clone();
        SetI32(hd, 12, h);
        SetI32(hd, 16, w);
        SetI32(hd, 20, w * 4);
        SetI32(hd, 28, mips);
        uint flags = U32(hd, 8);
        uint caps = U32(hd, 108);
        if (withChain) { flags |= 0x00020000u; caps |= 0x00400008u; }
        else { flags &= ~0x00020000u; caps &= ~0x00400008u; }
        SetU32(hd, 8, flags);
        SetU32(hd, 108, caps);

        string tmp = Path.Combine(Path.GetTempPath(), "cndds_" + Guid.NewGuid().ToString("N") + ".tmp");
        try
        {
            using (FileStream fs = new FileStream(tmp, FileMode.Create, FileAccess.Write, FileShare.None))
            {
                fs.Write(hd, 0, Hdr);
                fs.Write(img, 0, img.Length);
                if (withChain)
                {
                    byte[] cur = img;
                    int cw = w, ch = h;
                    while (cw > 1 || ch > 1)
                    {
                        int nw = Math.Max(1, cw >> 1);
                        int nh = Math.Max(1, ch >> 1);
                        cur = Down(cur, cw, ch, nw, nh);
                        fs.Write(cur, 0, cur.Length);
                        cw = nw; ch = nh;
                    }
                }
            }
            File.Copy(tmp, p, true);
        }
        finally
        {
            if (File.Exists(tmp)) File.Delete(tmp);
        }
    }

    // Byte level diff of everything after the image plane (mip chain audit).
    public static string CompareTail(string a, string b)
    {
        byte[] x = File.ReadAllBytes(a);
        byte[] y = File.ReadAllBytes(b);
        DdsInfo ia = Info(a);
        int from = Hdr + ia.ImageBytes;
        if (x.Length != y.Length) return string.Format("length {0} != {1}", x.Length, y.Length);
        int n = 0, mx = 0;
        for (int i = from; i < x.Length; i++)
        {
            int dlt = Math.Abs(x[i] - y[i]);
            if (dlt != 0) { n++; if (dlt > mx) mx = dlt; }
        }
        return string.Format("tailBytes={0} differing={1} maxDelta={2}", x.Length - from, n, mx);
    }

    public static void Rebuild(string p, bool withChain)
    {
        byte[] b = ReadAll(p);
        int w = I32(b, 16);
        int h = I32(b, 12);
        byte[] hdr = new byte[Hdr];
        Buffer.BlockCopy(b, 0, hdr, 0, Hdr);
        byte[] img = new byte[(long)w * h * 4];
        Buffer.BlockCopy(b, Hdr, img, 0, img.Length);
        WriteFile(p, hdr, w, h, img, withChain);
    }

    public static void ResizeHeight(string p, int newH, bool withChain)
    {
        if (newH <= 0) throw new Exception("new height must be > 0");
        byte[] b = ReadAll(p);
        int w = I32(b, 16);
        int h = I32(b, 12);
        byte[] hdr = new byte[Hdr];
        Buffer.BlockCopy(b, 0, hdr, 0, Hdr);
        byte[] img = new byte[(long)w * newH * 4];
        int copyH = Math.Min(h, newH);
        Buffer.BlockCopy(b, Hdr, img, 0, w * copyH * 4);
        WriteFile(p, hdr, w, newH, img, withChain);
    }

    static void CheckRect(string what, int x, int y, int w, int h, int imgW, int imgH)
    {
        if (w <= 0 || h <= 0) throw new Exception(what + ": width/height must be > 0");
        if (x < 0 || y < 0 || x + w > imgW || y + h > imgH)
            throw new Exception(string.Format("{0} rect out of bounds: ({1},{2}) {3}x{4} in {5}x{6}", what, x, y, w, h, imgW, imgH));
    }

    // Two phase copy so overlapping same-file moves stay correct.
    public static void CopyRect(string src, int sx, int sy, string dst, int dx, int dy, int w, int h)
    {
        DdsInfo si = Info(src);
        DdsInfo di = Info(dst);
        CheckRect("source", sx, sy, w, h, si.Width, si.Height);
        CheckRect("target", dx, dy, w, h, di.Width, di.Height);
        byte[] sb = File.ReadAllBytes(src);
        byte[] rect = new byte[w * h * 4];
        for (int y = 0; y < h; y++)
            Buffer.BlockCopy(sb, Hdr + ((sy + y) * si.Width + sx) * 4, rect, y * w * 4, w * 4);
        byte[] db = File.ReadAllBytes(dst);
        for (int y = 0; y < h; y++)
            Buffer.BlockCopy(rect, y * w * 4, db, Hdr + ((dy + y) * di.Width + dx) * 4, w * 4);
        File.WriteAllBytes(dst, db);
    }

    // Default 0,0,0,0 clears to fully transparent.
    public static void FillRect(string p, int x, int y, int w, int h, int r, int g, int b, int a)
    {
        DdsInfo i = Info(p);
        CheckRect("fill", x, y, w, h, i.Width, i.Height);
        byte[] db = File.ReadAllBytes(p);
        byte[] px = new byte[w * 4];
        for (int k = 0; k < w; k++)
        {
            px[k * 4] = (byte)b;
            px[k * 4 + 1] = (byte)g;
            px[k * 4 + 2] = (byte)r;
            px[k * 4 + 3] = (byte)a;
        }
        for (int yy = 0; yy < h; yy++)
            Buffer.BlockCopy(px, 0, db, Hdr + ((y + yy) * i.Width + x) * 4, w * 4);
        File.WriteAllBytes(p, db);
    }

    public static void ImportPng(string png, string dst, int dx, int dy, int px, int py, int w, int h, bool fit)
    {
        DdsInfo di = Info(dst);
        byte[] pix;
        using (Bitmap raw = new Bitmap(png))
        {
            if (w <= 0) w = raw.Width - px;
            if (h <= 0) h = raw.Height - py;
            CheckRect("import", dx, dy, w, h, di.Width, di.Height);
            Rectangle rs = fit ? new Rectangle(0, 0, raw.Width, raw.Height) : new Rectangle(px, py, w, h);
            if (rs.X < 0 || rs.Y < 0 || rs.Right > raw.Width || rs.Bottom > raw.Height)
                throw new Exception(string.Format("png source rect out of bounds: ({0},{1}) {2}x{3} in {4}x{5}", rs.X, rs.Y, rs.Width, rs.Height, raw.Width, raw.Height));
            using (Bitmap cell = new Bitmap(w, h, PixelFormat.Format32bppArgb))
            {
                using (Graphics g = Graphics.FromImage(cell))
                {
                    g.CompositingMode = CompositingMode.SourceCopy;
                    g.InterpolationMode = InterpolationMode.HighQualityBicubic;
                    g.PixelOffsetMode = PixelOffsetMode.Half;
                    g.DrawImage(raw, new Rectangle(0, 0, w, h), rs, GraphicsUnit.Pixel);
                }
                BitmapData bd = cell.LockBits(new Rectangle(0, 0, w, h), ImageLockMode.ReadOnly, PixelFormat.Format32bppArgb);
                pix = new byte[w * h * 4];
                for (int y = 0; y < h; y++)
                    Marshal.Copy(new IntPtr(bd.Scan0.ToInt64() + (long)y * bd.Stride), pix, y * w * 4, w * 4);
                cell.UnlockBits(bd);
            }
        }
        byte[] db = File.ReadAllBytes(dst);
        for (int y = 0; y < h; y++)
            Buffer.BlockCopy(pix, y * w * 4, db, Hdr + ((dy + y) * di.Width + dx) * 4, w * 4);
        File.WriteAllBytes(dst, db);
    }

    // Per row (optionally per column cell) MD5 so a single changed row is provable.
    public static string[][] Rows(string p, int rowH, int maxRows, int cols)
    {
        byte[] b = ReadAll(p);
        int w = I32(b, 16);
        int h = I32(b, 12);
        if (rowH <= 0) rowH = h;
        if (cols < 1) cols = 1;
        int cw = w / cols;
        int rows = h / rowH;
        if (maxRows > 0 && maxRows < rows) rows = maxRows;
        string[][] res = new string[rows][];
        using (MD5 md5 = MD5.Create())
        {
            byte[] sink = new byte[cw * 4];
            for (int r = 0; r < rows; r++)
            {
                res[r] = new string[cols];
                for (int c = 0; c < cols; c++)
                {
                    md5.Initialize();
                    for (int y = 0; y < rowH; y++)
                    {
                        long off = Hdr + (long)((r * rowH + y) * w + c * cw) * 4;
                        md5.TransformBlock(b, (int)off, cw * 4, sink, 0);
                    }
                    md5.TransformFinalBlock(sink, 0, 0);
                    res[r][c] = Hex(md5.Hash);
                }
            }
        }
        return res;
    }

    public static void Preview(string p, string outPng, int cellW, int cellH, double scale, int maxRows, bool label, int gap)
    {
        DdsInfo i = Info(p);
        byte[] img = ImagePlane(p);
        using (Bitmap sheet = new Bitmap(i.Width, i.Height, PixelFormat.Format32bppArgb))
        {
            BitmapData bd = sheet.LockBits(new Rectangle(0, 0, i.Width, i.Height), ImageLockMode.WriteOnly, PixelFormat.Format32bppArgb);
            for (int y = 0; y < i.Height; y++)
                Marshal.Copy(img, y * i.Width * 4, new IntPtr(bd.Scan0.ToInt64() + (long)y * bd.Stride), i.Width * 4);
            sheet.UnlockBits(bd);

            int cw = cellW > 0 ? cellW : i.Width;
            int ch = cellH > 0 ? cellH : i.Height;
            int cols = Math.Max(1, i.Width / cw);
            int rows = Math.Max(1, i.Height / ch);
            if (maxRows > 0 && maxRows < rows) rows = maxRows;

            double sc = scale;
            if (sc <= 0)
            {
                double tot = cols * (double)cw;
                sc = tot > 1400 ? 1400.0 / tot : 1.0;
            }
            int ow = Math.Max(1, (int)Math.Round(cw * sc));
            int oh = Math.Max(1, (int)Math.Round(ch * sc));
            int W = cols * (ow + gap) - gap;
            int H = rows * (oh + gap) - gap;

            using (Bitmap outBmp = new Bitmap(W, H, PixelFormat.Format32bppArgb))
            using (Graphics g = Graphics.FromImage(outBmp))
            {
                g.Clear(Color.FromArgb(255, 34, 34, 42));
                using (SolidBrush lb = new SolidBrush(Color.FromArgb(255, 48, 48, 58)))
                {
                    int cs = 8;
                    for (int yy = 0; yy < H; yy += cs)
                        for (int xx = 0; xx < W; xx += cs)
                            if (((xx / cs) + (yy / cs)) % 2 == 0) g.FillRectangle(lb, xx, yy, cs, cs);
                }
                g.InterpolationMode = InterpolationMode.HighQualityBilinear;
                g.PixelOffsetMode = PixelOffsetMode.Half;
                using (Pen pen = new Pen(Color.FromArgb(70, 255, 255, 255)))
                {
                    for (int r = 0; r < rows; r++)
                    for (int c = 0; c < cols; c++)
                    {
                        Rectangle dr = new Rectangle(c * (ow + gap), r * (oh + gap), ow, oh);
                        g.DrawImage(sheet, dr, new Rectangle(c * cw, r * ch, cw, ch), GraphicsUnit.Pixel);
                        g.DrawRectangle(pen, dr.X, dr.Y, dr.Width - 1, dr.Height - 1);
                        if (label)
                        {
                            string t = "r" + r + "c" + c;
                            g.FillRectangle(Brushes.Black, dr.X + 1, dr.Y + 1, 40, 13);
                            using (Font f = new Font("Consolas", 8f, FontStyle.Bold))
                                g.DrawString(t, f, Brushes.LightCyan, dr.X + 2, dr.Y);
                        }
                    }
                }
                outBmp.Save(outPng, ImageFormat.Png);
            }
        }
    }
}
'@
}

# ---------------------------------------------------------------------------
# PowerShell wrappers
# ---------------------------------------------------------------------------

function Get-DdsInfo {
    param([string]$Path, [int]$RowHeight = 0, [int]$ColumnWidth = 0)
    if (-not $Path) { throw 'Get-DdsInfo: -Path required' }
    $i = [CnDds]::Info($Path)
    Write-Host ("{0}" -f [IO.Path]::GetFileName($Path))
    Write-Host ("  {0}x{1}  mips={2}  pitch={3}  bits={4}  fourcc='{5}'" -f $i.Width, $i.Height, $i.MipCount, $i.Pitch, $i.BitCount, $i.FourCC)
    Write-Host ("  len={0}  image={1}  chain={2}  (expected chain={3})" -f $i.FileLength, $i.ImageBytes, $i.ChainBytes, ([CnDds]::ChainBytes($i.Width, $i.Height)))
    Write-Host ("  flags=0x{0:X8}  caps=0x{1:X8}" -f $i.Flags, $i.Caps)
    if ($RowHeight -gt 0) {
        $rows = [Math]::Floor($i.Height / $RowHeight)
        Write-Host ("  rows={0} @{1}px  remainder={2}px" -f $rows, $RowHeight, ($i.Height % $RowHeight))
    }
    if ($ColumnWidth -gt 0) {
        Write-Host ("  cols={0} @{1}px  remainder={2}px" -f [Math]::Floor($i.Width / $ColumnWidth), $ColumnWidth, ($i.Width % $ColumnWidth))
    }
    Write-Host ("  md5={0}" -f [CnDds]::Md5File($Path))
    return $i
}

function Compare-DdsRows {
    param([string]$PathA, [string]$PathB, [int]$RowHeight, [int]$MaxRows = 0, [int]$Columns = 1)
    if (-not $PathA -or -not $PathB) { throw 'Compare-DdsRows: -PathA and -PathB required' }
    if ($RowHeight -le 0) { throw 'Compare-DdsRows: -RowHeight required' }
    $ra = [CnDds]::Rows($PathA, $RowHeight, $MaxRows, $Columns)
    $rb = [CnDds]::Rows($PathB, $RowHeight, $MaxRows, $Columns)
    $total = [Math]::Max($ra.Length, $rb.Length)
    $diff = New-Object System.Collections.ArrayList
    for ($r = 0; $r -lt $total; $r++) {
        $state = ''
        $hit = $false
        for ($c = 0; $c -lt $Columns; $c++) {
            $ha = '(none)'
            $hb = '(none)'
            if ($r -lt $ra.Length) { $ha = $ra[$r][$c] }
            if ($r -lt $rb.Length) { $hb = $rb[$r][$c] }
            if ($ha -ne $hb) { $hit = $true; $state += (" c{0}=DIFF" -f $c) } else { $state += (" c{0}=same" -f $c) }
        }
        if ($hit) { [void]$diff.Add($r); Write-Host ("row {0,3}:{1}" -f $r, $state) }
    }
    Write-Host ("rowsA={0} rowsB={1} diffRows={2} [{3}]" -f $ra.Length, $rb.Length, $diff.Count, ($diff -join ','))
    return $diff.ToArray()
}

function Copy-DdsRect {
    param([string]$Source, [string]$Target, [int]$SourceX = 0, [int]$SourceY = 0, [int]$TargetX = 0, [int]$TargetY = 0, [int]$Width = 0, [int]$Height = 0)
    if (-not $Source) { throw 'Copy-DdsRect: -Source required' }
    if (-not $Target) { $Target = $Source }
    if ($Width -le 0 -or $Height -le 0) { throw 'Copy-DdsRect: -Width and -Height required' }
    [CnDds]::CopyRect($Source, $SourceX, $SourceY, $Target, $TargetX, $TargetY, $Width, $Height)
    Write-Host ("COPY ({0},{1}) {2}x{3} -> ({4},{5})  [{6}]" -f $SourceX, $SourceY, $Width, $Height, $TargetX, $TargetY, [IO.Path]::GetFileName($Target))
    $t = [CnDds]::Info($Target)
    if ($t.MipCount -gt 1) { Write-Host ("  note: mip chain is stale, run Update-DdsMips -Path '{0}'" -f $Target) }
}

function Fill-DdsRect {
    param([string]$Target, [int]$X = 0, [int]$Y = 0, [int]$Width = 0, [int]$Height = 0, [string]$Color = '0,0,0,0')
    if (-not $Target) { throw 'Fill-DdsRect: -Target required' }
    if ($Width -le 0 -or $Height -le 0) { throw 'Fill-DdsRect: -Width and -Height required' }
    $p = @($Color -split ',' | ForEach-Object { [int]$_.Trim() })
    if ($p.Count -eq 3) { $p = @($p[0], $p[1], $p[2], 255) }
    if ($p.Count -ne 4) { throw 'Fill-DdsRect: -Color must be "r,g,b" or "r,g,b,a"' }
    [CnDds]::FillRect($Target, $X, $Y, $Width, $Height, $p[0], $p[1], $p[2], $p[3])
    Write-Host ("FILL ({0},{1}) {2}x{3} rgba={4}  [{5}]" -f $X, $Y, $Width, $Height, ($p -join ','), [IO.Path]::GetFileName($Target))
    $t = [CnDds]::Info($Target)
    if ($t.MipCount -gt 1) { Write-Host ("  note: mip chain is stale, run Update-DdsMips -Path '{0}'" -f $Target) }
}

function Import-DdsPng {
    param([string]$Png, [string]$Target, [int]$X = 0, [int]$Y = 0, [int]$PngX = 0, [int]$PngY = 0, [int]$Width = 0, [int]$Height = 0, [switch]$Fit)
    if (-not $Png -or -not $Target) { throw 'Import-DdsPng: -Png and -Target required' }
    [CnDds]::ImportPng($Png, $Target, $X, $Y, $PngX, $PngY, $Width, $Height, [bool]$Fit)
    Write-Host ("IMPORT {0} -> ({1},{2}) {3}x{4} fit={5}  [{6}]" -f [IO.Path]::GetFileName($Png), $X, $Y, $Width, $Height, [bool]$Fit, [IO.Path]::GetFileName($Target))
    $t = [CnDds]::Info($Target)
    if ($t.MipCount -gt 1) { Write-Host ("  note: mip chain is stale, run Update-DdsMips -Path '{0}'" -f $Target) }
}

function Resize-DdsHeight {
    param([string]$Path, [int]$NewHeight, [string]$Mode = 'Auto')
    if (-not $Path) { throw 'Resize-DdsHeight: -Path required' }
    if ($NewHeight -le 0) { throw 'Resize-DdsHeight: -NewHeight required' }
    $i = [CnDds]::Info($Path)
    switch ($Mode) {
        'Full' { $chain = $true }
        'Strip' { $chain = $false }
        default { $chain = ($i.MipCount -gt 1) }
    }
    [CnDds]::ResizeHeight($Path, $NewHeight, $chain)
    $n = [CnDds]::Info($Path)
    Write-Host ("RESIZE height {0} -> {1}  ({2} -> {3} bytes)  mips={4}  [{5}]" -f $i.Height, $n.Height, $i.FileLength, $n.FileLength, $n.MipCount, [IO.Path]::GetFileName($Path))
    if ($n.ChainBytes -ne [CnDds]::ChainBytes($n.Width, $n.Height) -and $n.MipCount -gt 1) { throw 'Resize-DdsHeight: chain length mismatch after write' }
}

function Update-DdsMips {
    param([string]$Path, [string]$Mode = 'Auto', [switch]$Quiet)
    if (-not $Path) { throw 'Update-DdsMips: -Path required' }
    $i = [CnDds]::Info($Path)
    switch ($Mode) {
        'Full' { $chain = $true }
        'Strip' { $chain = $false }
        default { $chain = ($i.MipCount -gt 1) }
    }
    $expect = [CnDds]::FullMipCount($i.Width, $i.Height)
    [CnDds]::Rebuild($Path, $chain)
    $n = [CnDds]::Info($Path)
    $want = if ($chain) { [CnDds]::ChainBytes($n.Width, $n.Height) } else { 0 }
    if ($n.ChainBytes -ne $want) { throw ("Update-DdsMips: chain mismatch, got {0} expected {1}" -f $n.ChainBytes, $want) }
    if (-not $Quiet) {
        Write-Host ("MIPS {0}  mips={1} (full={2})  chain={3}  len={4} -> {5}" -f [IO.Path]::GetFileName($Path), $n.MipCount, $expect, $n.ChainBytes, $i.FileLength, $n.FileLength)
    }
}

function Export-DdsPreview {
    param([string]$Path, [string]$Out, [int]$CellWidth = 0, [int]$CellHeight = 0, [double]$Scale = 0, [int]$MaxRows = 0, [switch]$Label, [int]$Gap = 6)
    if (-not $Path) { throw 'Export-DdsPreview: -Path required' }
    if (-not $Out) {
        $Out = Join-Path $env:TEMP ('cn-dds-preview-' + [IO.Path]::GetFileNameWithoutExtension($Path) + '.png')
    }
    $dir = Split-Path $Out -Parent
    if ($dir -and -not (Test-Path $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }
    [CnDds]::Preview($Path, $Out, $CellWidth, $CellHeight, $Scale, $MaxRows, [bool]$Label, $Gap)
    $i = [CnDds]::Info($Path)
    Write-Host ("PREVIEW {0}  {1}x{2}  cells={3}px x {4}px  -> {5}" -f [IO.Path]::GetFileName($Path), $i.Width, $i.Height, $(if ($CellWidth -gt 0) { $CellWidth } else { $i.Width }), $(if ($CellHeight -gt 0) { $CellHeight } else { $i.Height }), $Out)
    return $Out
}

# Sync-File: byte copy + MD5 verify.
# Use ONLY for the explicit test-library migration the user asks for
# (publish repo -> 4920\2950556522). It is not a default deploy step: the git
# repo is the only source of truth, and 2950556522 is a shared test dir that
# other sessions rewrite wholesale.
function Sync-File {
    param([string]$Source, [string]$Target)
    if (-not $Source -or -not $Target) { throw 'Sync-File: -Source and -Target required' }
    if (-not (Test-Path -LiteralPath $Source)) { throw ("Sync-File: missing source " + $Source) }
    $dir = Split-Path $Target -Parent
    if ($dir -and -not (Test-Path $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }
    [IO.File]::Copy($Source, $Target, $true)
    $a = [CnDds]::Md5File($Source)
    $b = [CnDds]::Md5File($Target)
    if ($a -ne $b) { throw ("Sync-File: md5 mismatch " + $a + " != " + $b) }
    Write-Host ("SYNC OK {0} -> {1}  md5={2}  (test-library migration only)" -f $Source, $Target, $a)
}
