"""Export original-narrative availability without exporting narrative text."""
from pathlib import Path
from zipfile import ZipFile
import argparse
from decimal import Decimal
import posixpath
import xml.etree.ElementTree as ET
import pandas as pd

NS = {'s': 'http://schemas.openxmlformats.org/spreadsheetml/2006/main'}

def extract_availability(source):
    with ZipFile(source) as book:
        shared = []
        if 'xl/sharedStrings.xml' in book.namelist():
            shared = [''.join(n.itertext()) for n in ET.fromstring(
                book.read('xl/sharedStrings.xml')).findall('s:si', NS)]
        workbook = ET.fromstring(book.read('xl/workbook.xml'))
        sheet = next(s for s in workbook.findall('s:sheets/s:sheet', NS)
                     if s.get('name') == 'All_Narratives')
        rel_id = sheet.get('{http://schemas.openxmlformats.org/officeDocument/2006/relationships}id')
        rels = ET.fromstring(book.read('xl/_rels/workbook.xml.rels'))
        target = next(r.get('Target') for r in rels if r.get('Id') == rel_id)
        sheet_path = target.lstrip('/') if target.startswith('/') else posixpath.normpath('xl/' + target)
        rows = ET.fromstring(book.read(sheet_path)).findall('s:sheetData/s:row', NS)
        def cells(row):
            result = {}
            for c in row.findall('s:c', NS):
                v = c.find('s:v', NS)
                inline = c.find('s:is', NS)
                value = ((shared[int(v.text)] if c.get('t') == 's' else v.text or '')
                         if v is not None else ''.join(inline.itertext()) if inline is not None else '')
                result[''.join(x for x in c.get('r') if x.isalpha())] = value.strip()
            return result
        headers = cells(rows[0])
        id_col = next(k for k, v in headers.items() if v == 'ident')
        text_col = next(k for k, v in headers.items() if v == 'va_narrative')
        result = []
        for row in rows[1:]:
            values = cells(row)
            ident = values.get(id_col, '')
            if not ident:
                continue
            # Excel may store numeric identifiers in scientific notation.
            if '.' in ident or 'e' in ident.lower():
                number = Decimal(ident)
                if number != number.to_integral_value():
                    raise ValueError('Non-integer narrative identifier')
                ident = str(int(number))
            result.append({'ident': ident, 'has_original_narrative': bool(values.get(text_col, ''))})
    frame = pd.DataFrame(result)
    if frame.ident.duplicated().any():
        raise ValueError('Duplicate narrative identifiers')
    return frame

if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--source', required=True, type=Path)
    parser.add_argument('--output', required=True, type=Path)
    args = parser.parse_args()
    extract_availability(args.source).to_csv(args.output, index=False)
