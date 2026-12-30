/// Storage/domain invariant failures shared by persistence implementations.
class UnsupportedTimelineStorageSchemaException extends FormatException {
  UnsupportedTimelineStorageSchemaException(Object? version)
      : super('Unsupported Timeline storage schema version: $version.');
}

class DuplicateTimelineItemIdException extends FormatException {
  DuplicateTimelineItemIdException(String id)
      : super('Duplicate Timeline item id: $id.');
}

class DuplicateProjectIdException extends FormatException {
  DuplicateProjectIdException(String id) : super('Duplicate Project id: $id.');
}

class DuplicateCategoryIdException extends FormatException {
  DuplicateCategoryIdException(String id)
      : super('Duplicate Category id: $id.');
}

class DuplicateTagIdException extends FormatException {
  DuplicateTagIdException(String id) : super('Duplicate Tag id: $id.');
}

class MissingFollowUpParentReferenceException extends FormatException {
  MissingFollowUpParentReferenceException(String id)
      : super(
            'FollowUp parent must reference an existing tracked subject: $id.');
}

class MissingProjectReferenceException extends FormatException {
  MissingProjectReferenceException(String id)
      : super('Tracked subject references a missing Project: $id.');
}

class MissingCategoryReferenceException extends FormatException {
  MissingCategoryReferenceException(String id)
      : super('Tracked subject references a missing Category: $id.');
}

class MissingTagReferenceException extends FormatException {
  MissingTagReferenceException(String id)
      : super('Tracked subject references a missing Tag: $id.');
}

class TrackedSubjectCannotBecomeFollowUpException extends FormatException {
  TrackedSubjectCannotBecomeFollowUpException(String id)
      : super(
            'A Timeline item with existing FollowUps cannot become a FollowUp: $id.');
}
