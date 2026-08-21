import 'package:flutter/rendering.dart';

CrossAxisAlignment crossAxisAlignmentFor(TextAlign align) => switch (align) {
      TextAlign.left => CrossAxisAlignment.start,
      TextAlign.center => CrossAxisAlignment.center,
      TextAlign.right => CrossAxisAlignment.end,
      TextAlign.justify => CrossAxisAlignment.start,
    };
