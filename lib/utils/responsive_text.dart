import 'package:flutter/material.dart';

double responsiveFont(BuildContext context, double baseSize) {
  double width = MediaQuery.of(context).size.width;
  if (width < 400) return baseSize;
  if (width < 800) return baseSize * 1.1;
  return baseSize * 1.2;
}
