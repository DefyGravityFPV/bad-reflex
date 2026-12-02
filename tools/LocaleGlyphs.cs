using System;
using System.Collections.Generic;
using System.Drawing;
using System.Drawing.Text;
using System.IO;
using System.Text;

internal static class LocaleGlyphs
{
    private const int Height = 20;
    private const int MaxWidth = 16;

    private static void Main(string[] args)
    {
        var codes = new SortedSet<int>();
        for (int code = 32; code < 127; code++) codes.Add(code);
        string copy = File.ReadAllText(args[0], Encoding.UTF8);
        for (int i = 0; i < copy.Length; i++)
        {
            int code = char.ConvertToUtf32(copy, i);
            if (code > 127) codes.Add(code);
            if (code > 0xFFFF) i++;
        }
        if (codes.Count > 1024) throw new InvalidDataException("Too many glyphs for one radio atlas.");

        using (var source = new PrivateFontCollection())
        using (var surface = new Bitmap(MaxWidth, Height))
        using (var canvas = Graphics.FromImage(surface))
        using (var format = (StringFormat)StringFormat.GenericTypographic.Clone())
        using (var output = new BinaryWriter(File.Create(args[2])))
        {
            source.AddFontFile(args[1]);
            using (var face = new Font(source.Families[0], 15, FontStyle.Regular, GraphicsUnit.Pixel))
            {
                canvas.TextRenderingHint = TextRenderingHint.AntiAliasGridFit;
                format.FormatFlags |= StringFormatFlags.MeasureTrailingSpaces | StringFormatFlags.NoWrap
                    | StringFormatFlags.NoFontFallback;
                output.Write(Encoding.ASCII.GetBytes("BRF1"));
                output.Write((ushort)codes.Count);
                foreach (int code in codes)
                {
                    string text = char.ConvertFromUtf32(code);
                    canvas.Clear(Color.Black);
                    canvas.DrawString(text, face, Brushes.White, 0, -1, format);
                    int width = (int)Math.Ceiling(canvas.MeasureString(text, face, MaxWidth, format).Width);
                    if (width > MaxWidth) throw new InvalidDataException("Glyph too wide U+" + code.ToString("X4"));
                    width = Math.Max(1, width);
                    int marked = 0;
                    output.Write((uint)code);
                    output.Write((byte)width);
                    for (int y = 0; y < Height; y++)
                    {
                        for (int block = 0; block < MaxWidth / 8; block++)
                        {
                            byte mask = 0;
                            for (int bit = 0; bit < 8; bit++)
                            {
                                int x = block * 8 + bit;
                                if (x < width && surface.GetPixel(x, y).R >= 84)
                                {
                                    mask |= (byte)(128 >> bit);
                                    marked++;
                                }
                            }
                            output.Write(mask);
                        }
                    }
                    if (marked == 0 && !char.IsWhiteSpace(text, 0))
                        throw new InvalidDataException("Missing glyph U+" + code.ToString("X4"));
                }
            }
        }
    }
}
