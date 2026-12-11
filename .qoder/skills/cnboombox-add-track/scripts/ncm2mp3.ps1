# ncm2mp3.ps1 - decrypt a NetEase .ncm and produce a headerless 128kbps mp3.
# Usage:
#   powershell -NoProfile -ExecutionPolicy Bypass -File ncm2mp3.ps1 -Source <in.ncm> -Target <out.mp3>
# Optional: -Ffmpeg <ffmpeg.exe> -Bitrate 128
param(
    [Parameter(Mandatory = $true)][string]$Source,
    [Parameter(Mandatory = $true)][string]$Target,
    [string]$Ffmpeg = 'D:\Program Files\JiJiDown\OrderEXE\ffmpeg.exe',
    [int]$Bitrate = 128
)
$ErrorActionPreference = 'Stop'

if (-not (Test-Path -LiteralPath $Source)) { throw ('source not found: ' + $Source) }
if (-not (Test-Path -LiteralPath $Ffmpeg)) { throw ('ffmpeg not found: ' + $Ffmpeg) }

$code = @"
using System;
using System.IO;
using System.Security.Cryptography;
using System.Text;

public static class NcmDecTool {
    static byte[] BuildKeyBox(byte[] key) {
        var box = new byte[256];
        for (int i = 0; i < 256; i++) box[i] = (byte)i;
        byte lastByte = 0; int keyOffset = 0;
        for (int i = 0; i < 256; i++) {
            byte swap = box[i];
            byte c = (byte)((swap + lastByte + key[keyOffset]) & 0xff);
            keyOffset++; if (keyOffset >= key.Length) keyOffset = 0;
            box[i] = box[c]; box[c] = swap;
            lastByte = c;
        }
        return box;
    }
    static byte[] XorHead(byte[] d, int pos, byte[] box) {
        var r = new byte[4];
        for (int i = 0; i < 4; i++) {
            int j = (i + 1) & 0xff;
            r[i] = (byte)(d[pos + i] ^ box[(box[j] + box[(box[j] + j) & 0xff]) & 0xff]);
        }
        return r;
    }
    static byte[] Xor(byte[] d, int pos, byte[] box) {
        int len = d.Length - pos;
        var outp = new byte[len];
        int start = 0;
        while (start < len) {
            int n = Math.Min(0x8000, len - start);
            for (int i = 0; i < n; i++) {
                int j = (i + 1) & 0xff;
                outp[start + i] = (byte)(d[pos + start + i] ^ box[(box[j] + box[(box[j] + j) & 0xff]) & 0xff]);
            }
            start += n;
        }
        return outp;
    }
    public static string Decode(string source, string dest) {
        byte[] d = File.ReadAllBytes(source);
        string magic = Encoding.ASCII.GetString(d, 0, 8);
        if (magic != "CTENFDAM") throw new Exception("bad magic: " + magic);
        int pos = 10;
        int keyLen = BitConverter.ToInt32(d, pos); pos += 4;
        byte[] key = new byte[keyLen];
        Buffer.BlockCopy(d, pos, key, 0, keyLen); pos += keyLen;
        for (int i = 0; i < key.Length; i++) key[i] ^= 0x64;
        byte[] core = new byte[] { 0x68, 0x7A, 0x48, 0x52, 0x41, 0x6D, 0x73, 0x6F, 0x35, 0x6B, 0x49, 0x6E, 0x62, 0x61, 0x78, 0x57 };
        using (var aes = Aes.Create()) {
            aes.Mode = CipherMode.ECB;
            aes.Padding = PaddingMode.PKCS7;
            aes.Key = core;
            var dec = aes.CreateDecryptor();
            byte[] plain = dec.TransformFinalBlock(key, 0, key.Length);
            byte[] audioKey = new byte[plain.Length - 17];
            Buffer.BlockCopy(plain, 17, audioKey, 0, audioKey.Length);
            int metaLen = BitConverter.ToInt32(d, pos); pos += 4 + metaLen;
            pos += 5;
            int coverLen = BitConverter.ToInt32(d, pos); pos += 4;
            int n = BitConverter.ToInt32(d, pos); pos += 4;
            byte[] box = BuildKeyBox(audioKey);
            int[] cands = new int[] { pos + coverLen, pos + coverLen + 4, pos + coverLen + 8, pos + n, pos + n + 8, pos + coverLen - 4, pos + 8 };
            int picked = -1;
            foreach (int c in cands) {
                if (c < 0 || c + 4 >= d.Length) continue;
                byte[] head = XorHead(d, c, box);
                bool id3 = head[0] == 0x49 && head[1] == 0x44 && head[2] == 0x33;
                bool mp3 = head[0] == 0xFF && (head[1] & 0xE0) == 0xE0;
                if (id3 || mp3) { picked = c; break; }
            }
            if (picked < 0) throw new Exception("no valid audio start found");
            File.WriteAllBytes(dest, Xor(d, picked, box));
            return string.Format("keyLen={0} audioKey={1} coverLen={2} n={3} start={4} bytes={5}",
                keyLen, audioKey.Length, coverLen, n, picked, d.Length - picked);
        }
    }
}
"@
Add-Type -TypeDefinition $code -Language CSharp

$work = Join-Path $env:TEMP ('ncm2mp3-' + [guid]::NewGuid().ToString('N').Substring(0, 8))
New-Item -ItemType Directory -Path $work | Out-Null

try {
    $raw = Join-Path $work 'raw.mp3'
    [NcmDecTool]::Decode($Source, $raw)
    $b = [IO.File]::ReadAllBytes($raw)
    'decoded: head={0:X2} {1:X2} {2:X2} size={3}' -f $b[0], $b[1], $b[2], $b.Length

    $out = Join-Path $work 'out.mp3'
    & $Ffmpeg -y -hide_banner -loglevel error -i $raw -vn -b:a ($Bitrate.ToString() + 'k') -id3v2_version 0 -write_id3v1 0 -map_metadata -1 $out
    if ($LASTEXITCODE -ne 0) { throw ('ffmpeg failed, exit ' + $LASTEXITCODE) }

    $b2 = [IO.File]::ReadAllBytes($out)
    if ($b2[0] -ne 0xFF -or (($b2[1] -band 0xE0) -ne 0xE0)) {
        throw ('unexpected encoded head: {0:X2} {1:X2} {2:X2}' -f $b2[0], $b2[1], $b2[2])
    }
    'encoded: head={0:X2} {1:X2} {2:X2} size={3} bitrate={4}k' -f $b2[0], $b2[1], $b2[2], $b2.Length, $Bitrate

    Copy-Item -LiteralPath $out -Destination $Target -Force
    'target: ' + $Target + ' ' + (Get-Item -LiteralPath $Target).Length
}
finally {
    Remove-Item -LiteralPath $work -Recurse -Force -ErrorAction SilentlyContinue
}
