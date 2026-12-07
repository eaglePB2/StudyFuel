<?php

namespace App\Support;

use Symfony\Component\HttpFoundation\StreamedResponse;

/** CSV download for the admin exports: UTF-8 with BOM (Excel), formula-looking cells neutralised. */
final class Csv
{
    /** Cells starting with = + - @ tab or CR would run as formulas in a spreadsheet: prefix a quote. A phone number ("+60 12-345 6789") is left alone. */
    public static function cell(mixed $value): string
    {
        $text = (string) $value;
        $risky = $text !== '' && str_contains("=+-@\t\r", $text[0]) && ! preg_match('/^\+?[0-9][0-9 ()-]*$/', $text);

        return $risky ? "'".$text : $text;
    }

    /**
     * @param  list<string>  $header
     * @param  iterable<list<mixed>>  $rows
     */
    public static function download(string $filename, array $header, iterable $rows): StreamedResponse
    {
        return response()->streamDownload(function () use ($header, $rows): void {
            $out = fopen('php://output', 'w');
            fwrite($out, "\xEF\xBB\xBF");
            foreach ([$header, ...$rows] as $row) {
                fputcsv($out, array_map(self::cell(...), $row), escape: '');
            }
            fclose($out);
        }, $filename, ['Content-Type' => 'text/csv; charset=UTF-8']);
    }
}
