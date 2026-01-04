class Translation {
  late String fr;
  late String en;
  late String nl;

  Translation({required this.fr, required this.en, required this.nl});

  Translation.fromJson(Map<String, dynamic> json) {
    fr = json['fr'];
    en = json['en'];
    nl = json['nl'];
  }

  String operator [](String key) {
    switch (key) {
      case 'fr':
        return fr;
      case 'nl':
        return nl;
      default:
        return en;
    }
  }

  Map<String, dynamic> toJson() {
    return {'en': en, 'fr': fr, 'nl': nl};
  }

  @override
  String toString() => 'Translation{fr: $fr, en: $en, nl: $nl}';
}
