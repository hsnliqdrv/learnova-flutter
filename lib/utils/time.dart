String readableTime(double timeInHours) {
  if (timeInHours < 1) {
    if (timeInHours * 60 < 1) {
      return '${(timeInHours * 60 * 60).round()} seconds';
    };
    return '${(timeInHours * 60).round()} minutes';
  } else if (timeInHours < 24) {
    return '${timeInHours.round()} hours';
  } else {
    final days = timeInHours ~/ 24;
    final hours = timeInHours % 24;
    return '$days days, $hours hours';
  }
}