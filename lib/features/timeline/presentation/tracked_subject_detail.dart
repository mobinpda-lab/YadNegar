import 'dart:async';

import 'package:flutter/foundation.dart' show ValueListenable, listEquals;
import 'package:flutter/material.dart';
import 'package:yadnegar/theme/app_fonts.dart';
import 'package:yadnegar/theme/app_theme.dart';
import 'package:yadnegar/core/presentation/yadnegar_floating_item_card.dart';
import 'package:yadnegar/core/presentation/yadnegar_floating_menu_button.dart';
import 'package:yadnegar/core/presentation/persian_datetime_formatter.dart';
import 'package:yadnegar/core/presentation/persian_datetime_selection.dart';
import 'package:yadnegar/core/presentation/persian_duration_formatter.dart';
import 'package:yadnegar/features/timeline/application/add_timeline_follow_up.dart';
import 'package:yadnegar/features/timeline/application/edit_timeline_item.dart';
import 'package:yadnegar/features/timeline/application/delete_timeline_item.dart';
import 'package:yadnegar/features/timeline/application/restore_timeline_item.dart';
import 'package:yadnegar/features/timeline/application/load_timeline_follow_ups.dart';
import 'package:yadnegar/features/timeline/application/load_tracked_subjects.dart';
import 'package:yadnegar/features/timeline/application/manage_taxonomy.dart';
import 'package:yadnegar/features/timeline/application/record_medication_consumption.dart';
import 'package:yadnegar/features/timeline/application/timeline_reminder_scheduler.dart';
import 'package:yadnegar/core/time/yadnegar_temporal_engine.dart';
import 'package:yadnegar/features/timeline/domain/timeline_item.dart';
import 'package:yadnegar/features/timeline/domain/event_timing_policy.dart';
import 'package:yadnegar/features/timeline/domain/yadnegar_taxonomy.dart';
import 'package:yadnegar/features/timeline/domain/yadnegar_project.dart';
import 'package:yadnegar/features/timeline/presentation/project_scope.dart';
import 'package:yadnegar/features/timeline/presentation/follow_up_editor_sheet.dart';
import 'package:yadnegar/features/timeline/presentation/medication_consumption_timing_badge.dart';
import 'package:yadnegar/features/timeline/presentation/tracked_subject_edit_screen.dart';
import 'package:yadnegar/features/timeline/presentation/tracked_subject_pdf_actions.dart';
import 'package:yadnegar/features/timeline/presentation/tracked_subject_pdf_scope.dart';
import 'package:yadnegar/features/timeline/presentation/timeline_persian_pickers.dart';
import 'package:yadnegar/features/timeline/presentation/timeline_item_type_presentation.dart';

typedef TrackedSubjectDetailClock = DateTime Function();

enum TrackedSubjectDetailInitialAction { edit, delete }

class _FollowUpTimelineEntry {
  const _FollowUpTimelineEntry({required this.followUp});
  final TimelineItem followUp;
  DateTime get sortAt => followUp.timelineAt;
}
