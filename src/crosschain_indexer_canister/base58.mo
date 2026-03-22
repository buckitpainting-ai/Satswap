import Array  "mo:base/Array";
import Nat8   "mo:base/Nat8";
import Nat32  "mo:base/Nat32";
import Text   "mo:base/Text";
import Char   "mo:base/Char";

/// Base58 encoding/decoding using the Bitcoin/Solana alphabet.
/// Alphabet: 123456789ABCDEFGHJKLMNPQRSTUVWXYZabcdefghijkmnopqrstuvwxyz
module {

  // 58-character alphabet as ASCII byte values
  private let ALPHABET : [Nat8] = [
    49, 50, 51, 52, 53, 54, 55, 56, 57,          // '1'..'9'
    65, 66, 67, 68, 69, 70, 71, 72,              // 'A'..'H'
    74, 75, 76, 77, 78,                           // 'J'..'N'
    80, 81, 82, 83, 84, 85, 86, 87, 88, 89, 90,  // 'P'..'Z'
    97, 98, 99, 100, 101, 102, 103, 104,          // 'a'..'h'
    105, 106, 107,                                 // 'i'..'k'
    109, 110, 111, 112, 113, 114, 115, 116,        // 'm'..'t'
    117, 118, 119, 120, 121, 122                   // 'u'..'z'
  ];

  // Reverse lookup: ASCII index → base58 digit (255 = invalid char)
  // Alphabet: 123456789 ABCDEFGHJKLMNPQRSTUVWXYZabcdefghijkmnopqrstuvwxyz
  private let DECODE : [Nat8] = [
    255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255, // 0-15
    255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255, // 16-31
    255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255, // 32-47
    255,  0,  1,  2,  3,  4,  5,  6,  7,  8,255,255,255,255,255,255, // 48-63  '0'-'9' (skip '0')
    255,  9, 10, 11, 12, 13, 14, 15, 16,255, 17, 18, 19, 20, 21,255, // 64-79  'A'-'O' (skip 'I','O')
     22, 23, 24, 25, 26, 27, 28, 29, 30, 31, 32,255,255,255,255,255, // 80-95  'P'-'Z'
    255, 33, 34, 35, 36, 37, 38, 39, 40, 41, 42, 43,255, 44, 45, 46, // 96-111 'a'-'o' (skip 'l')
     47, 48, 49, 50, 51, 52, 53, 54, 55, 56, 57,255,255,255,255,255, // 112-127 'p'-'z'
    255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255, // 128-143
    255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255, // 144-159
    255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255, // 160-175
    255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255, // 176-191
    255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255, // 192-207
    255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255, // 208-223
    255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255, // 224-239
    255,255,255,255,255,255,255,255,255,255,255,255,255,255,255,255  // 240-255
  ];

  /// Encode raw bytes to a Base58 string.
  public func encode(input : [Nat8]) : Text {
    let inSize = input.size();
    if (inSize == 0) { return "" };

    // Count leading zero bytes → each becomes a leading '1'
    var leadingZeros = 0;
    label lz for (b in input.vals()) {
      if (b == 0) { leadingZeros += 1 } else { break lz }
    };

    // Working buffer: worst-case size is ceil(inSize * log(256) / log(58))
    let bufSize = inSize * 137 / 100 + 2;
    let buf = Array.init<Nat>(bufSize, 0);

    var outputLen = 0;
    for (byteVal in input.vals()) {
      var carry : Nat = Nat8.toNat(byteVal);
      var i = bufSize;
      var j = 0;
      label inner loop {
        if (i == 0) { break inner };
        i -= 1;
        if (carry == 0 and j >= outputLen) { break inner };
        carry += buf[i] * 256;
        buf[i] := carry % 58;
        carry   := carry / 58;
        j += 1;
      };
      if (carry > 0) {
        buf[0] := buf[0] + carry;
      };
      if (j > outputLen) { outputLen := j };
    };

    // Find first significant (non-zero) position in buf
    var start = 0;
    label sk while (start < bufSize and buf[start] == 0) {
      start += 1
    };

    // Assemble result text
    var result = "";
    var k = 0;
    while (k < leadingZeros) {
      result #= "1";
      k += 1;
    };
    var idx = start;
    while (idx < bufSize) {
      let alphaIdx = buf[idx];
      if (alphaIdx < 58) {
        let asciiCode = Nat8.toNat(ALPHABET[alphaIdx]);
        result #= Text.fromChar(Char.fromNat32(Nat32.fromNat(asciiCode)));
      };
      idx += 1;
    };
    result
  };

  /// Decode a Base58 string to bytes.
  /// Returns null if any character is outside the alphabet.
  public func decode(input : Text) : ?[Nat8] {
    let chars = Text.toArray(input);
    let inSize = chars.size();
    if (inSize == 0) { return ?[] };

    // Leading '1' characters → leading zero bytes
    var leadingZeros = 0;
    label lz for (c in chars.vals()) {
      if (c == '1') { leadingZeros += 1 } else { break lz }
    };

    let bufSize = inSize * 733 / 1000 + 2;
    let buf = Array.init<Nat8>(bufSize, 0);
    var outputLen = 0;

    for (c in chars.vals()) {
      let ascii = Nat32.toNat(Char.toNat32(c));
      if (ascii >= 256) { return null };
      let digit = DECODE[ascii];
      if (digit == 255) { return null };
      var carry : Nat = Nat8.toNat(digit);
      var i = bufSize;
      var j = 0;
      label inner loop {
        if (i == 0) { break inner };
        i -= 1;
        if (carry == 0 and j >= outputLen) { break inner };
        let v : Nat = Nat8.toNat(buf[i]) * 58 + carry;
        buf[i] := Nat8.fromNat(v % 256);
        carry   := v / 256;
        j += 1;
      };
      if (j > outputLen) { outputLen := j };
    };

    var start = 0;
    label sk while (start < bufSize and buf[start] == 0) {
      start += 1
    };

    let sigBytes = bufSize - start;
    let outSize  = leadingZeros + sigBytes;
    let out = Array.tabulate<Nat8>(outSize, func(i : Nat) : Nat8 {
      if (i < leadingZeros) { 0 }
      else { buf[start + (i - leadingZeros)] }
    });
    ?out
  };
}
