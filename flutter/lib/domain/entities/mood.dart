enum ReadingMood {
  calm,
  curious,
  hopeful,
  motivated,
  comforted,
  challenged,
  escapist,
  reflective,
  focused,
  tired,
  restless,
  sad,
  inspired,
}

extension ReadingMoodLabel on ReadingMood {
  String get label => switch (this) {
        ReadingMood.calm => 'Calm',
        ReadingMood.curious => 'Curious',
        ReadingMood.hopeful => 'Hopeful',
        ReadingMood.motivated => 'Motivated',
        ReadingMood.comforted => 'Comforted',
        ReadingMood.challenged => 'Challenged',
        ReadingMood.escapist => 'Escapist',
        ReadingMood.reflective => 'Reflective',
        ReadingMood.focused => 'Focused',
        ReadingMood.tired => 'Tired',
        ReadingMood.restless => 'Restless',
        ReadingMood.sad => 'Sad',
        ReadingMood.inspired => 'Inspired',
      };
}
