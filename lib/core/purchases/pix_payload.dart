/// Builds a Pix **"Copia e Cola"** (BR Code / EMV® QR Code) payload.
///
/// This is the static Pix code standardized by the Banco Central: a string the
/// user pastes into their bank app to pay. It works with any bank/key type
/// (here a random/EVP key). No network, no SDK — pure string assembly plus the
/// mandatory CRC16 checksum, so it's fully unit-testable.
library;

/// CRC-16/CCITT-FALSE (poly 0x1021, init 0xFFFF) over the ASCII [input],
/// returned as 4 uppercase hex chars. This is the checksum Pix requires in the
/// trailing `6304` field. Test vector: `pixCrc16('123456789') == '29B1'`.
String pixCrc16(String input) {
  var crc = 0xFFFF;
  for (final b in input.codeUnits) {
    crc ^= (b << 8) & 0xFFFF;
    for (var i = 0; i < 8; i++) {
      if ((crc & 0x8000) != 0) {
        crc = ((crc << 1) ^ 0x1021) & 0xFFFF;
      } else {
        crc = (crc << 1) & 0xFFFF;
      }
    }
  }
  return crc.toRadixString(16).toUpperCase().padLeft(4, '0');
}

/// One EMV TLV field: 2-digit id + 2-digit length + value.
String _tlv(String id, String value) =>
    '$id${value.length.toString().padLeft(2, '0')}$value';

/// Uppercases, strips Portuguese diacritics, drops anything but A–Z/0–9/space,
/// and truncates to [maxLen] — the EMV name/city fields are ASCII and bounded.
String _ascii(String s, int maxLen) {
  const from = 'ÁÀÂÃÄÉÈÊËÍÌÎÏÓÒÔÕÖÚÙÛÜÇáàâãäéèêëíìîïóòôõöúùûüç';
  const to = 'AAAAAEEEEIIIIOOOOOUUUUCaaaaaeeeeiiiiooooouuuuc';
  final buf = StringBuffer();
  for (final r in s.runes) {
    final ch = String.fromCharCode(r);
    final i = from.indexOf(ch);
    buf.write(i >= 0 ? to[i] : ch);
  }
  final cleaned =
      buf.toString().toUpperCase().replaceAll(RegExp('[^A-Z0-9 ]'), '');
  final trimmed =
      cleaned.length > maxLen ? cleaned.substring(0, maxLen) : cleaned;
  return trimmed.trim();
}

/// Assembles a static Pix Copia-e-Cola payload.
///
/// [key] is the Pix key (EVP/random, e-mail, phone or CPF). [merchantName] and
/// [merchantCity] are shown to the payer (ASCII, capped at 25/15). [amount],
/// when given, locks the value (e.g. 9.90). [txid] is the reference label
/// (`***` = unspecified, valid for a reusable static code).
String buildPixCopiaECola({
  required String key,
  required String merchantName,
  required String merchantCity,
  double? amount,
  String txid = '***',
  String? description,
}) {
  final merchantAccount = _tlv('26', [
    _tlv('00', 'br.gov.bcb.pix'),
    _tlv('01', key),
    if (description != null && description.trim().isNotEmpty)
      _tlv('02', _ascii(description, 40)),
  ].join());

  final body = [
    _tlv('00', '01'), // Payload Format Indicator
    _tlv('01', '11'), // Point of Initiation — static, reusable
    merchantAccount,
    _tlv('52', '0000'), // Merchant Category Code
    _tlv('53', '986'), // Currency — BRL
    if (amount != null) _tlv('54', amount.toStringAsFixed(2)),
    _tlv('58', 'BR'), // Country
    _tlv('59', _ascii(merchantName, 25)),
    _tlv('60', _ascii(merchantCity, 15)),
    _tlv('62', _tlv('05', txid)), // Additional data — reference label
  ].join();

  final withCrcTag = '${body}6304';
  return '$withCrcTag${pixCrc16(withCrcTag)}';
}
