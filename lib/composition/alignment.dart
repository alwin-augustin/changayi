import 'package:flutter/rendering.dart';

CrossAxisAlignment crossAxisAlignmentFor(TextAlign align) => switch (align) {
      TextAlign.left || TextAlign.start => CrossAxisAlignment.start,
      TextAlign.center => CrossAxisAlignment.center,
      TextAlign.right || TextAlign.end => CrossAxisAlignment.end,
      TextAlign.justify => CrossAxisAlignment.start,
    };
