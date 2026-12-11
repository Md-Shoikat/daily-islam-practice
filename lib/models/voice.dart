/// Recitation voice. Files: male `<id>.mp3`, female `<id>_female.mp3`.
enum Voice {
  male('পুরুষ', ''),
  female('মহিলা', '_female');

  const Voice(this.label, this.fileSuffix);

  final String label;

  /// Added to the id in the file name.
  final String fileSuffix;

  Voice get other => this == male ? female : male;

  static Voice fromName(String? name) =>
      Voice.values.firstWhere((v) => v.name == name, orElse: () => Voice.male);
}
