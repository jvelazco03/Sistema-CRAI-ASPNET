using System;
using System.Collections.Generic;
using System.IO;
using System.IO.Compression;
using System.Linq;
using System.Xml;
using ClosedXML.Excel;
using Dominio.Dominio;

namespace Gestion_de_Biblioteca.Services
{
    // File format and package handling only; never writes to the database.
    public static class ExcelCatalog
    {
        public static bool TryRead(Stream stream, Func<IEnumerable<int>> editorialIds, out List<Libro> candidates)
        {
            candidates = null;
            // Bound the expanded package before ClosedXML parses it.
            using (var archive = new ZipArchive(stream, ZipArchiveMode.Read, true))
            {
                if (archive.Entries.Count > 256 || archive.Entries.Sum(e => e.Length) > 16L * 1024 * 1024)
                    return false;
                var paths = new HashSet<string>(StringComparer.OrdinalIgnoreCase);
                long expanded = 0;
                var buffer = new byte[8192];
                foreach (var entry in archive.Entries)
                {
                    string name = entry.FullName.Replace('\\', '/');
                    if (name.StartsWith("/") || name.Contains(":") || name.Split('/').Contains("..") ||
                        !paths.Add(name) || name.StartsWith("xl/externalLinks/", StringComparison.OrdinalIgnoreCase) ||
                        name.StartsWith("xl/embeddings/", StringComparison.OrdinalIgnoreCase) ||
                        name.EndsWith("vbaProject.bin", StringComparison.OrdinalIgnoreCase))
                        return false;
                    using (var input = entry.Open())
                    {
                        int read; long entryBytes = 0;
                        while ((read = input.Read(buffer, 0, buffer.Length)) > 0)
                        {
                            expanded += read; entryBytes += read;
                            if (expanded > 16L * 1024 * 1024) return false;
                        }
                        if (entryBytes != entry.Length) return false;
                    }
                    if (name.EndsWith(".rels", StringComparison.OrdinalIgnoreCase))
                    {
                        using (var input = entry.Open())
                        using (var xml = XmlReader.Create(input, new XmlReaderSettings { DtdProcessing = DtdProcessing.Prohibit, XmlResolver = null, MaxCharactersInDocument = 16L * 1024 * 1024 }))
                            while (xml.Read()) if (xml.NodeType == XmlNodeType.Element && string.Equals(xml.GetAttribute("TargetMode"), "External", StringComparison.OrdinalIgnoreCase))
                                return false;
                    }
                }
            }
            stream.Position = 0;
            candidates = new List<Libro>();
            var codes = new HashSet<string>(StringComparer.OrdinalIgnoreCase);
            var allowed = new HashSet<int>(editorialIds());
            using (var workbook = new XLWorkbook(stream))
            {
                if (workbook.Worksheets.Count != 1) return false;
                var sheet = workbook.Worksheet(1);
                if (sheet.LastColumnUsed() == null || sheet.LastColumnUsed().ColumnNumber() != 6) return false;
                var headers = new[] { "CodigoLibro", "Titulo", "ISBN", "CodigoEditorial", "Precio", "Stock" };
                for (int col = 1; col <= headers.Length; col++)
                    if (sheet.Cell(1, col).HasFormula || sheet.Cell(1, col).GetString() != headers[col - 1])
                        return false;
                var last = sheet.LastRowUsed();
                if (last == null || last.RowNumber() > 501) return false;
                for (int row = 2; row <= last.RowNumber(); row++)
                {
                    for (int col = 1; col <= 6; col++)
                        if (sheet.Cell(row, col).HasFormula) return false;
                    decimal editorialValue, stockValue, price;
                    if (!sheet.Cell(row,4).TryGetValue<decimal>(out editorialValue) ||
                        !sheet.Cell(row,5).TryGetValue<decimal>(out price) ||
                        !sheet.Cell(row,6).TryGetValue<decimal>(out stockValue) ||
                        editorialValue != decimal.Truncate(editorialValue) || editorialValue <= 0 || editorialValue > int.MaxValue ||
                        stockValue != decimal.Truncate(stockValue) || stockValue < 0 || stockValue > int.MaxValue)
                        return false;
                    int editorial = (int)editorialValue, stock = (int)stockValue;
                    var item = new Libro { CodigoLibro = sheet.Cell(row,1).GetString().Trim(),
                        Titulo = sheet.Cell(row,2).GetString().Trim(), ISBN = sheet.Cell(row,3).GetString().Trim(),
                        CodigoEditorial = editorial, Precio = price, Stock = stock };
                    if (!LibroRules.IsValid(item) || !allowed.Contains(editorial) || !codes.Add(item.CodigoLibro)) return false;
                    candidates.Add(item);
                }
            }
            if (candidates.Count == 0) return false;
            return true;
        }

        public static byte[] Write(IEnumerable<Libro> libros)
        {
            using (var workbook = new XLWorkbook())
            {
                var ws = workbook.Worksheets.Add("Libros");
                ws.Cell(1, 1).Value = "CodigoLibro";
                ws.Cell(1, 2).Value = "Titulo";
                ws.Cell(1, 3).Value = "ISBN";
                ws.Cell(1, 4).Value = "CodigoEditorial";
                ws.Cell(1, 5).Value = "Precio";
                ws.Cell(1, 6).Value = "Stock";

                int fila = 2;
                foreach (var libro in libros)
                {
                    ws.Cell(fila, 1).Value = libro.CodigoLibro;
                    ws.Cell(fila, 2).Value = libro.Titulo;
                    ws.Cell(fila, 3).Value = libro.ISBN;
                    ws.Cell(fila, 4).Value = libro.CodigoEditorial;
                    ws.Cell(fila, 5).Value = libro.Precio;
                    ws.Cell(fila, 6).Value = libro.Stock;
                    fila++;
                }

                using (var stream = new MemoryStream())
                {
                    workbook.SaveAs(stream);
                    stream.Position = 0;
                    return stream.ToArray();
                }
            }
        }
    }
}
