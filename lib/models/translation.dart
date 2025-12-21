class Translation {
  String? fr;
  String? en;
  String? nl;

  Translation({this.fr, this.en, this.nl});

  Translation.fromJson(Map<String, dynamic> json) {
    fr = json['fr'];
    en = json['en'];
    nl = json['nl'];
  }

  @override
  String toString() => 'Translation{fr: $fr, en: $en, nl: $nl}';
}
