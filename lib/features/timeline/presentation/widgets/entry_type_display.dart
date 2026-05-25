import 'package:flutter/material.dart';

import '../../../../features/timeline/domain/timeline_entry.dart';
import '../../../../shared/theme/app_theme.dart';

extension EntryTypeDisplay on EntryType {
  String get displayLabel => switch (this) {
        EntryType.built => 'BUILT IT',
        EntryType.survived => 'SURVIVED',
        EntryType.figuredOut => 'FIGURED OUT',
        EntryType.showedUp => 'SHOWED UP',
        EntryType.received => 'RECEIVED',
      };

  Color get color => switch (this) {
        EntryType.built => AppColors.amber,
        EntryType.survived => AppColors.rose,
        EntryType.figuredOut => AppColors.teal,
        EntryType.showedUp => AppColors.sage,
        EntryType.received => AppColors.dustyBlue,
      };
}
