import 'package:flutter/material.dart';

/// Colours of the holiday drawings (snow, lanterns, petals…). Things with a
/// colour of their own, so they are the same in every theme; only what falls
/// over the content differs by brightness, to show on it.
abstract final class HolidayPalette {
  static const white = Color(0xFFFFFFFF);
  static const gold = Color(0xFFE8B13A);
  static const goldLight = Color(0xFFFFD257);
  static const cream = Color(0xFFFFE9A8);
  static const red = Color(0xFFD3222A);
  static const redDark = Color(0xFFA9151D);
  static const cord = Color(0xFF8A5A1C);

  // Snow is blue-grey on a light theme, where white would not show.
  static const snowLight = [Color(0x9E6C92C4), Color(0x8C8CAAD4)];
  static const snowDark = [Color(0xD9FFFFFF), Color(0xB3D6E8FF)];
  static const snowBurst = [
    Color(0xFF5F93D6),
    Color(0xFF86B0E6),
    Color(0xFFD64545),
  ];
  static const snowBankLight = Color(0xF5FFFFFF);
  static const snowBankDark = Color(0xEBE8F0FC);
  static const snowBankEdge = Color(0xB38CA5C8);

  static const wire = Color(0xFF2F5C40);
  static const socket = Color(0xFF8A8A8A);
  static const bulbs = [
    Color(0xFFFF544A),
    Color(0xFFFFC846),
    Color(0xFF5AC878),
    Color(0xFF60AAFF),
  ];
  static const pine = [Color(0xFF1D6B3C), Color(0xFF23804A), Color(0xFF2B9558)];
  static const trunk = Color(0xFF7A4A24);

  static const petals = [
    Color(0xFFF58FAE),
    Color(0xFFF9B3C6),
    Color(0xFFF6B71D),
    Color(0xFFFFD04F),
  ];
  static const peach = Color(0xFFF58FAE);
  static const apricot = Color(0xFFF6B71D);
  static const stamen = Color(0xFFC4441F);
  static const branch = Color(0xFF6B4527);
  static const pot = Color(0xFFC23B2C);
  static const leaf = Color(0xFF2F8A45);
  static const kumquat = Color(0xFFF59A1B);
  static const kumquatShine = Color(0xFFFFD98A);
  static const lanternGlow = Color(0xFFFF783C);
  static const lanternRib = Color(0x8C78080E);
  static const lanternShine = Color(0x59FFBE96);
  static const coins = [apricot, goldLight, Color(0xFFE8A020)];

  static const batLight = Color(0xFF3B2A52);
  static const batDark = Color(0xFFA58FCE);
  static const batEye = Color(0xFFFFB02E);
  static const webLight = Color(0x6B463C5A);
  static const webDark = Color(0x6BD2CDE1);
  static const spiderLight = Color(0xFF2C2238);
  static const spiderDark = Color(0xFFB9B0C9);
  static const pumpkinOuter = Color(0xFFEE7A17);
  static const pumpkinInner = Color(0xFFD9660D);
  static const pumpkinFront = Color(0xFFF58A26);
  static const pumpkinGlow = Color(0xFFFF8C1E);
  static const pumpkinStem = Color(0xFF4D6B2A);
  static const pumpkinDim = Color(0xFFFFC846);
  static const pumpkinLit = Color(0xFFFFF078);
  static const spooky = [pumpkinFront, Color(0xFF8E5BD0)];

  static const paper = [
    gold,
    Color(0xFF5A57D6),
    Color(0xFFE35D8F),
    Color(0xFF2FA6A0),
  ];
  static const bunting = Color(0xFF808080);

  static const starLanterns = [
    Color(0xFFE0342F),
    Color(0xFF2F9E6D),
    Color(0xFFC0418E),
    Color(0xFFE58A1D),
  ];
  static const starRing = Color(0xFFC8902A);
  static const moonGlow = Color(0xFFFFE28C);
  static const crater = Color(0x59E2BA60);
  static const rabbit = Color(0xFFA87A3A);

  static const hearts = [
    Color(0xFFE8476F),
    Color(0xFFF27E9D),
    Color(0xFFC92A55),
    Color(0xFFF7A9BD),
  ];
  static const thread = Color(0xFFB98592);
}
