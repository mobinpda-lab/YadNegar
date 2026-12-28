import 'package:flutter_test/flutter_test.dart';
import 'package:yadnegar/theme/app_theme.dart';
import 'package:yadnegar/features/timeline/presentation/project_management_sheet.dart';

void main() {
  test('project and taxonomy palettes retain their approved swatches', () {
    expect(
      YadNegarProductColors.projectPalette,
      <int>[
        0xFF5B4BDB,
        0xFF3176D5,
        0xFF25A55A,
        0xFFE69A17,
        0xFFD9516A,
        0xFF8A56C6,
        0xFF258D8B,
        0xFF795548,
      ],
    );
    expect(
      YadNegarProductColors.taxonomyPalette,
      <int>[
        0xFF5B4BDB,
        0xFF3176D5,
        0xFF25A55A,
        0xFFE69A17,
        0xFFD9516A,
        0xFF8A56C6,
        0xFF258D8B,
        0xFF607D8B,
      ],
    );
    expect(
      YadNegarProductColors.projectPalette.take(7),
      YadNegarProductColors.taxonomyPalette.take(7),
    );
    expect(
      YadNegarProductColors.projectPalette.first,
      YadNegarProductColors.defaultIdentity,
    );
    expect(
      YadNegarProductColors.taxonomyPalette.first,
      YadNegarProductColors.defaultIdentity,
    );
    expect(
      ProjectManagementSheet.palette,
      YadNegarProductColors.projectPalette,
    );
  });
}
