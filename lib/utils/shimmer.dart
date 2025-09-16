import 'package:shimmer/shimmer.dart';
import 'package:flutter/material.dart';

Widget shimmerLoader({double height = double.infinity, double width = double.infinity}) {
  return Shimmer.fromColors(
    baseColor: Colors.grey[300]!,
    highlightColor: Colors.grey[100]!,
    child: Container(
      height: height,
      width: width,
      decoration: BoxDecoration(
        color: Colors.white,
        // borderRadius: BorderRadius.circular(8),
      ),
    ),
  );
}
