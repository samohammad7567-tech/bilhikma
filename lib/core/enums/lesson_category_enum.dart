enum LessonCategory {
  lessons('lessons'),
  live('live'),
  books('books'),

  pictures('pictures'),
  assessments('assessments');

  const LessonCategory(this.key);

  final String key;
}
