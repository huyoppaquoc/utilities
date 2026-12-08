import 'package:flutter/material.dart';

enum Utility { base64, url, time }

extension UtilityDetails on Utility {
  String get title => switch (this) {
    Utility.base64 => 'Base64 encoder',
    Utility.url => 'URL encoder',
    Utility.time => 'Unix time',
  };

  String get description => switch (this) {
    Utility.base64 => 'Encode or decode text with Base64.',
    Utility.url => 'Make text safe to use in a URL.',
    Utility.time => 'Convert between dates and Unix timestamps.',
  };

  IconData get icon => switch (this) {
    Utility.base64 => Icons.data_object_rounded,
    Utility.url => Icons.link_rounded,
    Utility.time => Icons.schedule_rounded,
  };

  String get category => switch (this) {
    Utility.base64 || Utility.url => 'TEXT',
    Utility.time => 'TIME',
  };
}
