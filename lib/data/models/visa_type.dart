enum VisaTypeId {
  usB1b2,
  usF1,
  ukVisitor,
  schengen;

  static VisaTypeId fromString(String value) {
    switch (value) {
      case 'us_b1b2':
        return VisaTypeId.usB1b2;
      case 'us_f1':
        return VisaTypeId.usF1;
      case 'uk_visitor':
        return VisaTypeId.ukVisitor;
      default:
        if (value.startsWith('schengen_')) return VisaTypeId.schengen;
        throw ArgumentError('Unknown visa type: $value');
    }
  }
}

class VisaType {
  final String id;
  final String nameEn;
  final String nameTr;
  final String nameAr;
  final String? countryCode;

  const VisaType({
    required this.id,
    required this.nameEn,
    required this.nameTr,
    required this.nameAr,
    this.countryCode,
  });

  bool get isSchengen => id.startsWith('schengen_');
}
