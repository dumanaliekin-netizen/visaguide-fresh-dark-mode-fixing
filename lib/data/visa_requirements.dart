// lib/data/visa_requirements.dart
//
// Static visa document requirements for VisaGuide.
// All data is compiled from the following official sources:
//   - US Embassy Ankara: https://tr.usembassy.gov/tr/viseler-tr/gocer-olmayan-vizeler/
//   - US Dept of State DS-160 portal: https://ceac.state.gov/genniv/
//   - SEVIS / FMJfee: https://www.fmjfee.com
//   - UK Visas & Immigration: https://www.gov.uk/standard-visitor-visa
//   - VFS Global Turkey (UK): https://www.vfsglobal.co.uk/turkey/
//   - European Commission Schengen: https://home-affairs.ec.europa.eu/policies/schengen-borders-and-visa_en
//   - German Embassy Ankara (VFS): https://tuerkei.diplo.de
//   - French Embassy Ankara: https://tr.ambafrance.org
//   - Netherlands Consulate Istanbul (VFS): https://www.netherlandsworldwide.nl
//   - VFS Global Turkey (Schengen countries)
//
// Researched: 2026-05-26
// TODO: Re-verify all requirements every 6 months — embassy requirements change frequently.

// ---------------------------------------------------------------------------
// Models
// ---------------------------------------------------------------------------

class DocumentRequirement {
  final String id;
  final String nameEn;
  final String nameTr;
  final String nameAr;
  final String descriptionEn;
  final String descriptionTr;
  final String descriptionAr;
  final bool isRequired;
  final String category; // identity | financial | travel | employment | academic | insurance | form | other

  const DocumentRequirement({
    required this.id,
    required this.nameEn,
    required this.nameTr,
    required this.nameAr,
    required this.descriptionEn,
    required this.descriptionTr,
    required this.descriptionAr,
    required this.isRequired,
    required this.category,
  });
}

class VisaRequirement {
  final String visaTypeId;
  final String nameEn;
  final String nameTr;
  final String nameAr;
  final List<DocumentRequirement> documents;

  const VisaRequirement({
    required this.visaTypeId,
    required this.nameEn,
    required this.nameTr,
    required this.nameAr,
    required this.documents,
  });
}

// ---------------------------------------------------------------------------
// Helpers
// ---------------------------------------------------------------------------

/// For schengen_XX visa types, returns the full localized name with country
/// (e.g. "Schengen Visa — Germany"). Returns empty string for non-schengen.
String visaDisplayName(String visaTypeId, String lang) {
  if (visaTypeId.startsWith('schengen_')) {
    final req = visaRequirements.where((r) => r.visaTypeId == visaTypeId).firstOrNull;
    if (req != null) {
      return switch (lang) {
        'tr' => req.nameTr,
        'ar' => req.nameAr,
        _ => req.nameEn,
      };
    }
  }
  return '';
}

/// Returns the flag emoji for a 2-letter ISO country code, e.g. 'de' → '🇩🇪'
String countryFlagEmoji(String isoCode) {
  return String.fromCharCodes(
    isoCode.toUpperCase().codeUnits.map((c) => c - 0x41 + 0x1F1E6),
  );
}

// ---------------------------------------------------------------------------
// US B1/B2 — Tourist / Business Visa
// Source: US Embassy Ankara, tr.usembassy.gov  (verified 2026-05-26)
// ---------------------------------------------------------------------------

const _usB1B2Documents = <DocumentRequirement>[
  DocumentRequirement(
    id: 'us_b1b2_passport',
    nameEn: 'Valid Passport',
    nameTr: 'Geçerli Pasaport',
    nameAr: 'جواز سفر ساري المفعول',
    descriptionEn:
        'Your current Turkish biometric passport must be valid for at least 6 months beyond your intended stay in the US. All previous passports must also be brought to the interview.',
    descriptionTr:
        'Güncel Türk biyometrik pasaportunuzun ABD\'deki planlanan kalış sürenizin en az 6 ay ötesine kadar geçerli olması gerekmektedir. Tüm eski pasaportlarınızı da mülakata getirmeniz zorunludur.',
    descriptionAr:
        'يجب أن يكون جواز سفرك التركي البيومتري الحالي صالحًا لمدة لا تقل عن 6 أشهر بعد انتهاء إقامتك المقصودة في الولايات المتحدة. يجب أيضًا إحضار جميع جوازات السفر القديمة إلى المقابلة.',
    isRequired: true,
    category: 'identity',
  ),
  DocumentRequirement(
    id: 'us_b1b2_ds160_confirmation',
    nameEn: 'DS-160 Confirmation Page',
    nameTr: 'DS-160 Onay Sayfası',
    nameAr: 'صفحة تأكيد نموذج DS-160',
    descriptionEn:
        'Printed confirmation page of the completed DS-160 Online Nonimmigrant Visa Application form, showing the barcode and application ID.',
    descriptionTr:
        'Çevrimiçi DS-160 Göçmen Olmayan Vize Başvuru Formu\'nun tamamlanmış baskı onay sayfası; barkod ve başvuru kimliğini içermelidir.',
    descriptionAr:
        'صفحة التأكيد المطبوعة لنموذج طلب تأشيرة DS-160 الإلكتروني، تُظهر الرمز الشريطي ومعرّف الطلب.',
    isRequired: true,
    category: 'form',
  ),
  DocumentRequirement(
    id: 'us_b1b2_photo',
    nameEn: 'US Visa Photo (51×51 mm)',
    nameTr: 'ABD Vize Fotoğrafı (51×51 mm)',
    nameAr: 'صورة تأشيرة أمريكية (51×51 ملم)',
    descriptionEn:
        'One colour photograph taken within the last 6 months: 51×51 mm, white background, neutral expression, no glasses, printed on matte or glossy photo paper.',
    descriptionTr:
        'Son 6 ay içinde çekilmiş bir renkli fotoğraf: 51×51 mm, beyaz arka plan, nötr ifade, gözlüksüz, mat veya parlak fotoğraf kağıdına baskılı.',
    descriptionAr:
        'صورة ملونة واحدة التُقطت خلال الأشهر الستة الماضية: 51×51 ملم، خلفية بيضاء، تعبير محايد، بدون نظارات، مطبوعة على ورق صور مطفي أو لامع.',
    isRequired: true,
    category: 'identity',
  ),
  DocumentRequirement(
    id: 'us_b1b2_interview_appointment',
    nameEn: 'Interview Appointment Confirmation',
    nameTr: 'Mülakat Randevu Onayı',
    nameAr: 'تأكيد موعد المقابلة',
    descriptionEn:
        'Printed appointment confirmation letter from the US Embassy Ankara or US Consulate Istanbul scheduling system (ustraveldocs.com).',
    descriptionTr:
        'ABD Büyükelçiliği Ankara veya ABD Başkonsolosluğu İstanbul randevu sisteminden (ustraveldocs.com) alınan baskılı randevu onay mektubu.',
    descriptionAr:
        'خطاب تأكيد الموعد المطبوع من نظام جدولة السفارة الأمريكية في أنقرة أو القنصلية الأمريكية في إسطنبول (ustraveldocs.com).',
    isRequired: true,
    category: 'form',
  ),
  DocumentRequirement(
    id: 'us_b1b2_visa_fee_receipt',
    nameEn: 'MRV Fee Payment Receipt',
    nameTr: 'MRV Vize Ücreti Ödeme Makbuzu',
    nameAr: 'إيصال دفع رسوم MRV',
    descriptionEn:
        'Proof of payment of the non-refundable MRV (Machine Readable Visa) application fee, paid through ustraveldocs.com before scheduling the interview.',
    descriptionTr:
        'Mülakat randevusu alınmadan önce ustraveldocs.com üzerinden ödenen iade edilemez MRV (Makine Okunabilir Vize) başvuru ücretinin ödeme kanıtı.',
    descriptionAr:
        'إثبات دفع رسوم طلب التأشيرة غير القابلة للاسترداد (MRV)، المدفوعة عبر ustraveldocs.com قبل تحديد موعد المقابلة.',
    isRequired: true,
    category: 'form',
  ),
  DocumentRequirement(
    id: 'us_b1b2_bank_statement',
    nameEn: 'Bank Statement (Last 3–6 Months)',
    nameTr: 'Banka Hesap Dökümü (Son 3–6 Ay)',
    nameAr: 'كشف حساب بنكي (آخر 3-6 أشهر)',
    descriptionEn:
        'Official bank statement showing sufficient funds for your trip. Ideally covering the last 6 months, stamped and signed by the bank branch. Savings, salary, and investment accounts are all acceptable.',
    descriptionTr:
        'Seyahatiniz için yeterli fon göstere resmi banka hesap dökümü. Tercihen son 6 ayı kapsayan, banka şubesi tarafından mühürlenmiş ve imzalanmış belge. Tasarruf, maaş ve yatırım hesapları kabul edilmektedir.',
    descriptionAr:
        'كشف حساب بنكي رسمي يُظهر أموالًا كافية لرحلتك. يُفضل أن يغطي الأشهر الستة الأخيرة، مختوم وموقع من فرع البنك. الحسابات الادخارية والرواتب والاستثمارات مقبولة.',
    isRequired: true,
    category: 'financial',
  ),
  DocumentRequirement(
    id: 'us_b1b2_employment_letter',
    nameEn: 'Employment Letter',
    nameTr: 'İşe Giriş / Çalışma Belgesi',
    nameAr: 'خطاب العمل',
    descriptionEn:
        'An official letter from your employer on company letterhead, stating your position, salary, length of employment, approved leave dates, and confirmation that you will return after your trip.',
    descriptionTr:
        'İşvereninizden şirket antetli kağıda yazılmış resmi mektup; pozisyonunuzu, maaşınızı, çalışma sürenizi, onaylı izin tarihlerini ve seyahat sonrası işe döneceğinizin teyidini içermelidir.',
    descriptionAr:
        'خطاب رسمي من صاحب العمل على ورق الشركة ذي الرأسية، يوضح منصبك ومرتبك ومدة عملك وتواريخ الإجازة المعتمدة وتأكيد عودتك بعد الرحلة.',
    isRequired: false, // situational: required for employed; self-employed provide tax records
    category: 'employment',
  ),
  DocumentRequirement(
    id: 'us_b1b2_travel_itinerary',
    nameEn: 'Flight Reservation (Itinerary)',
    nameTr: 'Uçuş Rezervasyonu (Güzergah)',
    nameAr: 'حجز الرحلة الجوية (خط السير)',
    descriptionEn:
        'Round-trip flight reservation showing your entry and exit dates. A booking confirmation (not a purchased ticket) is sufficient. Do not purchase tickets before visa approval.',
    descriptionTr:
        'Giriş ve çıkış tarihlerinizi gösteren gidiş-dönüş uçuş rezervasyonu. Bir rezervasyon onayı (satın alınmış bilet değil) yeterlidir. Vize onaylanmadan önce bilet satın almayın.',
    descriptionAr:
        'حجز رحلة ذهاب وإياب يُظهر تواريخ الدخول والخروج. يكفي تأكيد الحجز (وليس تذكرة مشتراة). لا تشتري التذاكر قبل الموافقة على التأشيرة.',
    isRequired: true,
    category: 'travel',
  ),
  DocumentRequirement(
    id: 'us_b1b2_hotel_reservation',
    nameEn: 'Hotel / Accommodation Reservation',
    nameTr: 'Otel / Konaklama Rezervasyonu',
    nameAr: 'حجز الفندق / الإقامة',
    descriptionEn:
        'Hotel reservations or accommodation proof for the entire duration of your stay. If staying with friends or family, a host invitation letter with proof of their US status is required.',
    descriptionTr:
        'Konaklamanın tüm süresi için otel rezervasyonları veya konaklama kanıtı. Arkadaş veya aile yanında kalınacaksa, ABD statülerinin kanıtıyla birlikte davet mektubu gerekmektedir.',
    descriptionAr:
        'حجوزات فندقية أو دليل على الإقامة طوال مدة إقامتك. إذا كنت ستقيم مع أصدقاء أو أقارب، فمطلوب خطاب دعوة من المضيف مع إثبات وضعه في الولايات المتحدة.',
    isRequired: true,
    category: 'travel',
  ),
  DocumentRequirement(
    id: 'us_b1b2_ties_to_turkey',
    nameEn: 'Proof of Ties to Turkey',
    nameTr: 'Türkiye\'ye Bağlılık Kanıtı',
    nameAr: 'إثبات الروابط بتركيا',
    descriptionEn:
        'Documents demonstrating strong ties to Turkey ensuring your return: property deed (tapu), family registry (nüfus cüzdanı / aile cüzdanı), vehicle registration, or other assets.',
    descriptionTr:
        'Geri dönüşünüzü güvence altına alan Türkiye ile güçlü bağlarınızı gösteren belgeler: tapu senedi, nüfus cüzdanı / aile cüzdanı, araç tescil belgesi veya diğer varlıklar.',
    descriptionAr:
        'وثائق تُثبت روابطك القوية بتركيا لضمان عودتك: صك الملكية (الطابو)، سجل الأسرة، تسجيل السيارة، أو أصول أخرى.',
    isRequired: false, // strongly recommended; officer may ask
    category: 'other',
  ),
  DocumentRequirement(
    id: 'us_b1b2_previous_visas',
    nameEn: 'Previous US / International Visas',
    nameTr: 'Önceki ABD / Yurt Dışı Vizeler',
    nameAr: 'تأشيرات أمريكية / دولية سابقة',
    descriptionEn:
        'All previous passports containing prior US visas or visas to other countries (UK, Schengen, Canada, etc.) showing a history of travel and compliance with visa terms.',
    descriptionTr:
        'Önceki ABD vizelerini veya diğer ülkelerin vizelerini (İngiltere, Schengen, Kanada vb.) içeren tüm eski pasaportlar; seyahat geçmişinizi ve vize şartlarına uyumu gösterir.',
    descriptionAr:
        'جميع جوازات السفر القديمة التي تحتوي على تأشيرات أمريكية سابقة أو تأشيرات لدول أخرى (المملكة المتحدة، شنغن، كندا، إلخ) مما يُظهر تاريخ السفر والالتزام بشروط التأشيرة.',
    isRequired: false,
    category: 'identity',
  ),
];

// ---------------------------------------------------------------------------
// US F-1 — Student Visa
// Source: US Embassy Ankara, SEVIS/FMJfee, USCIS  (verified 2026-05-26)
// ---------------------------------------------------------------------------

const _usF1Documents = <DocumentRequirement>[
  DocumentRequirement(
    id: 'us_f1_passport',
    nameEn: 'Valid Passport',
    nameTr: 'Geçerli Pasaport',
    nameAr: 'جواز سفر ساري المفعول',
    descriptionEn:
        'Turkish biometric passport valid for at least 6 months beyond the intended period of stay in the US. All previous passports must also be brought to the interview.',
    descriptionTr:
        'ABD\'deki planlanan kalış süresinin en az 6 ay ötesine kadar geçerli Türk biyometrik pasaportu. Tüm eski pasaportlar da mülakata getirilmelidir.',
    descriptionAr:
        'جواز السفر التركي البيومتري صالح لمدة لا تقل عن 6 أشهر بعد انتهاء فترة الإقامة المقصودة في الولايات المتحدة. يجب أيضًا إحضار جميع جوازات السفر القديمة إلى المقابلة.',
    isRequired: true,
    category: 'identity',
  ),
  DocumentRequirement(
    id: 'us_f1_ds160_confirmation',
    nameEn: 'DS-160 Confirmation Page',
    nameTr: 'DS-160 Onay Sayfası',
    nameAr: 'صفحة تأكيد نموذج DS-160',
    descriptionEn:
        'Printed confirmation page of the completed DS-160 Online Nonimmigrant Visa Application, showing barcode and application ID number.',
    descriptionTr:
        'Tamamlanmış DS-160 Çevrimiçi Göçmen Olmayan Vize Başvurusu\'nun baskılı onay sayfası; barkod ve başvuru kimlik numarasını içermelidir.',
    descriptionAr:
        'صفحة التأكيد المطبوعة لنموذج طلب التأشيرة DS-160 الإلكتروني المكتمل، تُظهر الرمز الشريطي ورقم معرّف الطلب.',
    isRequired: true,
    category: 'form',
  ),
  DocumentRequirement(
    id: 'us_f1_sevis_receipt',
    nameEn: 'SEVIS I-901 Fee Receipt',
    nameTr: 'SEVIS I-901 Ücret Makbuzu',
    nameAr: 'إيصال رسوم SEVIS I-901',
    descriptionEn:
        'Proof of payment of the SEVIS I-901 fee (currently USD 350 for F-1), paid at fmjfee.com using your SEVIS ID from the I-20 form.',
    descriptionTr:
        'SEVIS I-901 ücretinin ödeme kanıtı (F-1 için şu an 350 ABD Doları), I-20 formundaki SEVIS Kimliğiniz kullanılarak fmjfee.com üzerinden ödenir.',
    descriptionAr:
        'إثبات دفع رسوم SEVIS I-901 (حاليًا 350 دولارًا أمريكيًا لـ F-1)، يُدفع على موقع fmjfee.com باستخدام رقم SEVIS الخاص بك من نموذج I-20.',
    isRequired: true,
    category: 'form',
  ),
  DocumentRequirement(
    id: 'us_f1_i20',
    nameEn: 'Form I-20 (Certificate of Eligibility)',
    nameTr: 'I-20 Formu (Uygunluk Belgesi)',
    nameAr: 'نموذج I-20 (شهادة الأهلية)',
    descriptionEn:
        'Original I-20 form issued and signed by your US school\'s Designated School Official (DSO). This is the core document proving your acceptance to an SEVP-approved program.',
    descriptionTr:
        'ABD okulunuzun Yetkili Okul Görevlisi (DSO) tarafından düzenlenmiş ve imzalanmış orijinal I-20 formu. Bu, SEVP onaylı bir programa kabul edildiğinizi kanıtlayan temel belgedir.',
    descriptionAr:
        'نموذج I-20 الأصلي الصادر والموقَّع من المسؤول المدرسي المعيَّن (DSO) في مدرستك الأمريكية. هذه هي الوثيقة الأساسية التي تُثبت قبولك في برنامج معتمد من SEVP.',
    isRequired: true,
    category: 'academic',
  ),
  DocumentRequirement(
    id: 'us_f1_photo',
    nameEn: 'US Visa Photo (51×51 mm)',
    nameTr: 'ABD Vize Fotoğrafı (51×51 mm)',
    nameAr: 'صورة تأشيرة أمريكية (51×51 ملم)',
    descriptionEn:
        'One colour photograph taken within the last 6 months: 51×51 mm, white background, neutral expression, no glasses, printed on matte or glossy photo paper.',
    descriptionTr:
        'Son 6 ay içinde çekilmiş bir renkli fotoğraf: 51×51 mm, beyaz arka plan, nötr ifade, gözlüksüz, mat veya parlak fotoğraf kağıdına baskılı.',
    descriptionAr:
        'صورة ملونة واحدة التُقطت خلال الأشهر الستة الماضية: 51×51 ملم، خلفية بيضاء، تعبير محايد، بدون نظارات، مطبوعة على ورق صور.',
    isRequired: true,
    category: 'identity',
  ),
  DocumentRequirement(
    id: 'us_f1_interview_appointment',
    nameEn: 'Interview Appointment Confirmation',
    nameTr: 'Mülakat Randevu Onayı',
    nameAr: 'تأكيد موعد المقابلة',
    descriptionEn:
        'Printed appointment confirmation from the US Embassy Ankara or Consulate Istanbul scheduling system (ustraveldocs.com).',
    descriptionTr:
        'ABD Büyükelçiliği Ankara veya Başkonsolosluk İstanbul randevu sisteminden (ustraveldocs.com) alınan baskılı randevu onayı.',
    descriptionAr:
        'تأكيد الموعد المطبوع من نظام جدولة السفارة الأمريكية في أنقرة أو القنصلية في إسطنبول (ustraveldocs.com).',
    isRequired: true,
    category: 'form',
  ),
  DocumentRequirement(
    id: 'us_f1_visa_fee_receipt',
    nameEn: 'MRV Fee Payment Receipt',
    nameTr: 'MRV Vize Ücreti Ödeme Makbuzu',
    nameAr: 'إيصال دفع رسوم MRV',
    descriptionEn:
        'Proof of payment of the non-refundable MRV visa application fee, paid through ustraveldocs.com before scheduling the interview.',
    descriptionTr:
        'Mülakat randevusu alınmadan önce ustraveldocs.com üzerinden ödenen iade edilemez MRV vize başvuru ücretinin ödeme kanıtı.',
    descriptionAr:
        'إثبات دفع رسوم طلب تأشيرة MRV غير القابلة للاسترداد، المدفوعة عبر ustraveldocs.com قبل تحديد موعد المقابلة.',
    isRequired: true,
    category: 'form',
  ),
  DocumentRequirement(
    id: 'us_f1_financial_proof',
    nameEn: 'Financial Support Proof',
    nameTr: 'Mali Destek Kanıtı',
    nameAr: 'إثبات الدعم المالي',
    descriptionEn:
        'Bank statements, scholarship letters, or sponsor affidavit (Form I-134) demonstrating sufficient funds to cover tuition and living expenses for the entire program duration.',
    descriptionTr:
        'Tüm program süresi boyunca öğrenim ücreti ve geçim masraflarını karşılamaya yetecek kadar fon bulunduğunu gösteren banka hesap dökümleri, burs mektupları veya sponsor yeminli beyanı (I-134 Formu).',
    descriptionAr:
        'كشوف حسابات بنكية أو خطابات منح دراسية أو إقرار كفيل (نموذج I-134) يُثبت توافر أموال كافية لتغطية الرسوم الدراسية ونفقات المعيشة طوال مدة البرنامج.',
    isRequired: true,
    category: 'financial',
  ),
  DocumentRequirement(
    id: 'us_f1_acceptance_letter',
    nameEn: 'University Acceptance Letter',
    nameTr: 'Üniversite Kabul Mektubu',
    nameAr: 'خطاب قبول الجامعة',
    descriptionEn:
        'Official letter of acceptance from the SEVP-approved US institution confirming admission to the specific program and start date.',
    descriptionTr:
        'SEVP onaylı ABD kurumundan belirli programa kabulü ve başlangıç tarihini onaylayan resmi kabul mektubu.',
    descriptionAr:
        'خطاب القبول الرسمي من المؤسسة الأمريكية المعتمدة من SEVP، الذي يؤكد القبول في البرنامج المحدد وتاريخ البدء.',
    isRequired: true,
    category: 'academic',
  ),
  DocumentRequirement(
    id: 'us_f1_academic_transcripts',
    nameEn: 'Academic Transcripts & Diplomas',
    nameTr: 'Akademik Transkript ve Diplomalar',
    nameAr: 'السجلات الأكاديمية والشهادات',
    descriptionEn:
        'Official transcripts and diplomas from all previously attended schools and universities, demonstrating academic qualifications for the intended program.',
    descriptionTr:
        'Daha önce devam edilen tüm okul ve üniversitelerden resmi transkriptler ve diplomalar; planlanan program için akademik yeterliliğinizi gösterir.',
    descriptionAr:
        'السجلات الأكاديمية الرسمية والشهادات من جميع المدارس والجامعات التي التحقت بها سابقًا، مما يُثبت مؤهلاتك الأكاديمية للبرنامج المقصود.',
    isRequired: true,
    category: 'academic',
  ),
  DocumentRequirement(
    id: 'us_f1_english_scores',
    nameEn: 'English Proficiency Test Scores',
    nameTr: 'İngilizce Yeterlilik Sınav Sonuçları',
    nameAr: 'نتائج اختبار الكفاءة في اللغة الإنجليزية',
    descriptionEn:
        'TOEFL, IELTS, or Duolingo English Test scores (or equivalent) demonstrating English language proficiency required by the institution.',
    descriptionTr:
        'Kurum tarafından gerekli görülen İngilizce dil yeterliliğini gösteren TOEFL, IELTS veya Duolingo İngilizce Testi puanları (veya eşdeğeri).',
    descriptionAr:
        'درجات اختبار TOEFL أو IELTS أو اختبار Duolingo للغة الإنجليزية (أو ما يعادلها) التي تُثبت كفاءتك اللغوية المطلوبة من المؤسسة.',
    isRequired: false, // situational — depends on program and school
    category: 'academic',
  ),
  DocumentRequirement(
    id: 'us_f1_ties_to_turkey',
    nameEn: 'Proof of Ties to Turkey (Intent to Return)',
    nameTr: 'Türkiye\'ye Bağlılık Kanıtı (Geri Dönüş Niyeti)',
    nameAr: 'إثبات الروابط بتركيا (نية العودة)',
    descriptionEn:
        'Documents showing intention to return to Turkey after studies: family ties, property ownership, job offer letters post-graduation, or career plans.',
    descriptionTr:
        'Eğitim sonrası Türkiye\'ye dönme niyetini gösteren belgeler: aile bağları, mülk sahipliği, mezuniyet sonrası iş teklif mektupları veya kariyer planları.',
    descriptionAr:
        'وثائق تُظهر نية العودة إلى تركيا بعد الدراسة: روابط عائلية، ملكية عقارية، خطابات عروض عمل بعد التخرج، أو خطط مهنية.',
    isRequired: false,
    category: 'other',
  ),
];

// ---------------------------------------------------------------------------
// UK Standard Visitor Visa
// Source: gov.uk, VFS Global Turkey  (verified 2026-05-26)
// ---------------------------------------------------------------------------

const _ukVisitorDocuments = <DocumentRequirement>[
  DocumentRequirement(
    id: 'uk_visitor_passport',
    nameEn: 'Valid Passport (+ All Previous Passports)',
    nameTr: 'Geçerli Pasaport (+ Tüm Eski Pasaportlar)',
    nameAr: 'جواز سفر ساري (+ جميع جوازات السفر السابقة)',
    descriptionEn:
        'Current Turkish passport plus all previous passports. The passport must be valid for the duration of your stay. UKVI reviews your full travel history across all passports.',
    descriptionTr:
        'Güncel Türk pasaportu ile birlikte tüm eski pasaportlar. Pasaport, konaklama süreniz boyunca geçerli olmalıdır. UKVI tüm pasaportlarınızdaki tam seyahat geçmişinizi inceler.',
    descriptionAr:
        'جواز السفر التركي الحالي بالإضافة إلى جميع جوازات السفر السابقة. يجب أن يكون جواز السفر صالحًا طوال مدة إقامتك. تراجع UKVI تاريخ سفرك الكامل عبر جميع جوازات السفر.',
    isRequired: true,
    category: 'identity',
  ),
  DocumentRequirement(
    id: 'uk_visitor_photo',
    nameEn: 'UK Visa Photo (35×45 mm)',
    nameTr: 'İngiltere Vize Fotoğrafı (35×45 mm)',
    nameAr: 'صورة تأشيرة المملكة المتحدة (35×45 ملم)',
    descriptionEn:
        'Two identical colour photographs taken within the last 6 months: 35×45 mm, light grey or cream background, neutral expression, no glasses, face covering 70–80% of the frame.',
    descriptionTr:
        'Son 6 ay içinde çekilmiş iki özdeş renkli fotoğraf: 35×45 mm, açık gri veya krem arka plan, nötr ifade, gözlüksüz, yüz çerçevenin %70–80\'ini kaplamalıdır.',
    descriptionAr:
        'صورتان ملونتان متطابقتان التُقطتا خلال الأشهر الستة الماضية: 35×45 ملم، خلفية رمادية فاتحة أو كريمية، تعبير محايد، بدون نظارات، الوجه يغطي 70-80% من الإطار.',
    isRequired: true,
    category: 'identity',
  ),
  DocumentRequirement(
    id: 'uk_visitor_bank_statement',
    nameEn: 'Bank Statement (Last 6 Months, Branch-Stamped)',
    nameTr: 'Banka Hesap Dökümü (Son 6 Ay, Şube Mühürlü)',
    nameAr: 'كشف حساب بنكي (آخر 6 أشهر، مختوم من الفرع)',
    descriptionEn:
        'Official bank statement for the last 6 months showing sufficient funds, ideally stamped and signed at the bank branch. Large unexplained deposits shortly before the application are a red flag.',
    descriptionTr:
        'Son 6 ayı kapsayan ve yeterli fon gösteren resmi banka hesap dökümü; tercihen banka şubesinde mühürlenmiş ve imzalanmış olmalıdır. Başvurudan hemen önce açıklanamayan büyük para yatırmaları olumsuz değerlendirilir.',
    descriptionAr:
        'كشف حساب بنكي رسمي للأشهر الستة الأخيرة يُظهر أموالًا كافية، يُفضل أن يكون مختومًا وموقعًا في فرع البنك. الودائع الكبيرة غير المفسَّرة قبيل التقديم مباشرةً تُعدّ علامة تحذيرية.',
    isRequired: true,
    category: 'financial',
  ),
  DocumentRequirement(
    id: 'uk_visitor_employment_letter',
    nameEn: 'Employment Letter (in English)',
    nameTr: 'İşe Giriş / Çalışma Belgesi (İngilizce)',
    nameAr: 'خطاب العمل (باللغة الإنجليزية)',
    descriptionEn:
        'Letter from employer on headed paper, in English or with certified English translation, stating position, salary, employment start date, approved leave, and confirmation of return to work.',
    descriptionTr:
        'İşverenden antetli kağıda, İngilizce veya onaylı İngilizce çevirisiyle; pozisyon, maaş, işe başlama tarihi, onaylı izin ve işe dönüş teyidini içeren mektup.',
    descriptionAr:
        'خطاب من صاحب العمل على ورق ذي رأسية، باللغة الإنجليزية أو مع ترجمة معتمدة للإنجليزية، يوضح المنصب والمرتب وتاريخ بداية العمل والإجازة المعتمدة وتأكيد العودة للعمل.',
    isRequired: false, // situational: employed applicants
    category: 'employment',
  ),
  DocumentRequirement(
    id: 'uk_visitor_accommodation_proof',
    nameEn: 'Accommodation Proof',
    nameTr: 'Konaklama Kanıtı',
    nameAr: 'إثبات الإقامة',
    descriptionEn:
        'Hotel reservations for the entire stay, or a signed invitation letter from your UK host with proof of their immigration status (passport bio-page or Biometric Residence Permit).',
    descriptionTr:
        'Konaklamanın tüm süresi için otel rezervasyonları veya İngiltere\'deki ev sahibinizden göçmenlik statüsünün kanıtıyla (pasaport biyografi sayfası veya Biyometrik İkamet İzni) birlikte imzalı davet mektubu.',
    descriptionAr:
        'حجوزات فندقية لكامل مدة الإقامة، أو خطاب دعوة موقَّع من مضيفك في المملكة المتحدة مع إثبات وضعه الهجري (صفحة البيانات الشخصية من جواز السفر أو تصريح الإقامة البيومتري).',
    isRequired: true,
    category: 'travel',
  ),
  DocumentRequirement(
    id: 'uk_visitor_travel_itinerary',
    nameEn: 'Flight / Travel Itinerary',
    nameTr: 'Uçuş / Seyahat Güzergahı',
    nameAr: 'خط سير الرحلة الجوية / السفر',
    descriptionEn:
        'Round-trip flight reservation or detailed travel itinerary showing your planned entry and departure dates from the UK. Do not purchase tickets before visa approval.',
    descriptionTr:
        'İngiltere\'den planlanan giriş ve ayrılış tarihlerinizi gösteren gidiş-dönüş uçuş rezervasyonu veya ayrıntılı seyahat programı. Vize onaylanmadan önce bilet satın almayın.',
    descriptionAr:
        'حجز رحلة ذهاب وإياب أو جدول سفر مفصَّل يُظهر تواريخ الدخول والمغادرة المخططة من المملكة المتحدة. لا تشتري التذاكر قبل الموافقة على التأشيرة.',
    isRequired: true,
    category: 'travel',
  ),
  DocumentRequirement(
    id: 'uk_visitor_travel_history',
    nameEn: 'Travel History Evidence',
    nameTr: 'Seyahat Geçmişi Kanıtı',
    nameAr: 'أدلة تاريخ السفر',
    descriptionEn:
        'Evidence of previous international travel such as prior UK/Schengen/US visa stamps in old passports, boarding passes, or travel receipts demonstrating responsible travel history.',
    descriptionTr:
        'Eski pasaportlardaki önceki İngiltere/Schengen/ABD vize damgaları, biniş kartları veya seyahat makbuzları gibi önceki uluslararası seyahatlerin kanıtı; sorumlu seyahat geçmişini gösterir.',
    descriptionAr:
        'أدلة على السفر الدولي السابق مثل ختم تأشيرة المملكة المتحدة/شنغن/أمريكا السابق في جوازات السفر القديمة، أو بطاقات الصعود، أو إيصالات السفر التي تُثبت تاريخ سفر مسؤول.',
    isRequired: false,
    category: 'other',
  ),
  DocumentRequirement(
    id: 'uk_visitor_purpose_letter',
    nameEn: 'Cover Letter / Purpose of Visit',
    nameTr: 'Ön Yazı / Ziyaret Amacı',
    nameAr: 'خطاب الغلاف / غرض الزيارة',
    descriptionEn:
        'A personal cover letter clearly explaining the purpose of your visit, your ties to Turkey, your planned activities in the UK, and your intention to return.',
    descriptionTr:
        'Ziyaret amacınızı, Türkiye ile bağlarınızı, İngiltere\'deki planlanan aktivitelerinizi ve geri dönüş niyetinizi açıkça anlatan kişisel ön yazı.',
    descriptionAr:
        'خطاب غلاف شخصي يشرح بوضوح غرض زيارتك وروابطك بتركيا وأنشطتك المخططة في المملكة المتحدة ونيتك في العودة.',
    isRequired: false,
    category: 'other',
  ),
];

// ---------------------------------------------------------------------------
// Schengen — Germany (DE)
// Source: German Embassy Ankara, tuerkei.diplo.de, VFS Global  (verified 2026-05-26)
// ---------------------------------------------------------------------------

const _schengenDeDocuments = <DocumentRequirement>[
  DocumentRequirement(
    id: 'schengen_de_passport',
    nameEn: 'Valid Passport',
    nameTr: 'Geçerli Pasaport',
    nameAr: 'جواز سفر ساري المفعول',
    descriptionEn:
        'Turkish biometric passport issued within the last 10 years, valid for at least 3 months beyond the intended return date, with at least 2 blank visa pages. All previous passports must be submitted.',
    descriptionTr:
        'Son 10 yıl içinde düzenlenmiş, planlanan dönüş tarihinden en az 3 ay sonrasına kadar geçerli ve en az 2 boş vize sayfası olan Türk biyometrik pasaportu. Tüm eski pasaportlar da teslim edilmelidir.',
    descriptionAr:
        'جواز سفر تركي بيومتري صادر خلال السنوات العشر الماضية، صالح لمدة لا تقل عن 3 أشهر بعد تاريخ العودة المقصودة، مع وجود صفحتين فارغتين على الأقل للتأشيرة. يجب تسليم جميع جوازات السفر السابقة أيضًا.',
    isRequired: true,
    category: 'identity',
  ),
  DocumentRequirement(
    id: 'schengen_de_application_form',
    nameEn: 'Schengen Visa Application Form',
    nameTr: 'Schengen Vize Başvuru Formu',
    nameAr: 'نموذج طلب تأشيرة شنغن',
    descriptionEn:
        'Completed and signed official Schengen visa application form. For Germany, submitted via VFS Global Turkey or the German Embassy website. Must be printed and signed by hand.',
    descriptionTr:
        'Tamamlanmış ve imzalanmış resmi Schengen vize başvuru formu. Almanya için VFS Global Türkiye veya Alman Büyükelçiliği web sitesi üzerinden gönderilir. Elle imzalanmış olarak baskılı teslim edilmelidir.',
    descriptionAr:
        'نموذج طلب تأشيرة شنغن الرسمي مكتمل الملء وموقَّع. بالنسبة لألمانيا، يُقدَّم عبر VFS Global تركيا أو موقع السفارة الألمانية. يجب طباعته والتوقيع عليه يدويًا.',
    isRequired: true,
    category: 'form',
  ),
  DocumentRequirement(
    id: 'schengen_de_photo',
    nameEn: 'Schengen Visa Photo (35×45 mm)',
    nameTr: 'Schengen Vize Fotoğrafı (35×45 mm)',
    nameAr: 'صورة تأشيرة شنغن (35×45 ملم)',
    descriptionEn:
        'Two identical colour photographs taken within the last 6 months: 35×45 mm, light background, neutral expression, no glasses (since 2022), face clearly visible without head coverings (except for religious reasons).',
    descriptionTr:
        'Son 6 ay içinde çekilmiş iki özdeş renkli fotoğraf: 35×45 mm, açık arka plan, nötr ifade, gözlüksüz (2022\'den itibaren), yüz net görünmeli ve başlık olmadan (dinî nedenler hariç).',
    descriptionAr:
        'صورتان ملونتان متطابقتان التُقطتا خلال الأشهر الستة الماضية: 35×45 ملم، خلفية فاتحة، تعبير محايد، بدون نظارات (منذ 2022)، الوجه مرئي بوضوح بدون أغطية للرأس (باستثناء الأسباب الدينية).',
    isRequired: true,
    category: 'identity',
  ),
  DocumentRequirement(
    id: 'schengen_de_travel_insurance',
    nameEn: 'Travel Medical Insurance (min. €30,000)',
    nameTr: 'Seyahat Sağlık Sigortası (min. 30.000 €)',
    nameAr: 'تأمين طبي للسفر (بحد أدنى 30,000 يورو)',
    descriptionEn:
        'Travel insurance covering all Schengen countries for the entire trip duration with minimum coverage of €30,000 for medical emergencies and repatriation. Policy must show validity dates and coverage area.',
    descriptionTr:
        'Tüm Schengen ülkelerini ve tüm seyahat süresini kapsayan, tıbbi acil durumlar ve tahliye için minimum 30.000 € teminatlı seyahat sigortası. Poliçede geçerlilik tarihleri ve kapsam alanı gösterilmelidir.',
    descriptionAr:
        'تأمين سفر يغطي جميع دول شنغن طوال مدة الرحلة بتغطية لا تقل عن 30,000 يورو للطوارئ الطبية والترحيل. يجب أن تُظهر الوثيقة تواريخ الصلاحية ومنطقة التغطية.',
    isRequired: true,
    category: 'insurance',
  ),
  DocumentRequirement(
    id: 'schengen_de_flight_reservation',
    nameEn: 'Round-Trip Flight Reservation',
    nameTr: 'Gidiş-Dönüş Uçuş Rezervasyonu',
    nameAr: 'حجز رحلة ذهاب وإياب',
    descriptionEn:
        'Confirmed round-trip flight reservation showing travel dates. A booking confirmation is sufficient — do not purchase tickets before visa approval.',
    descriptionTr:
        'Seyahat tarihlerini gösteren onaylı gidiş-dönüş uçuş rezervasyonu. Rezervasyon onayı yeterlidir — vize onaylanmadan önce bilet satın almayın.',
    descriptionAr:
        'حجز رحلة ذهاب وإياب مؤكد يُظهر تواريخ السفر. يكفي تأكيد الحجز — لا تشتري التذاكر قبل الموافقة على التأشيرة.',
    isRequired: true,
    category: 'travel',
  ),
  DocumentRequirement(
    id: 'schengen_de_accommodation',
    nameEn: 'Accommodation Proof',
    nameTr: 'Konaklama Kanıtı',
    nameAr: 'إثبات الإقامة',
    descriptionEn:
        'Hotel reservations for all nights in Germany (and other Schengen countries), or an invitation letter from a German host with Anmeldung (official German address registration) copy attached.',
    descriptionTr:
        'Almanya\'daki (ve diğer Schengen ülkelerindeki) tüm geceler için otel rezervasyonları veya Anmeldung (resmi Alman adres kaydı) kopyası eklenmiş Alman ev sahibinden davet mektubu.',
    descriptionAr:
        'حجوزات فندقية لجميع الليالي في ألمانيا (وغيرها من دول شنغن)، أو خطاب دعوة من مضيف ألماني مع نسخة من Anmeldung (تسجيل العنوان الرسمي الألماني) مرفقة.',
    isRequired: true,
    category: 'travel',
  ),
  DocumentRequirement(
    id: 'schengen_de_bank_statement',
    nameEn: 'Bank Statement (Last 3 Months)',
    nameTr: 'Banka Hesap Dökümü (Son 3 Ay)',
    nameAr: 'كشف حساب بنكي (آخر 3 أشهر)',
    descriptionEn:
        'Bank statements for the last 3 months showing sufficient funds (Germany requires approximately €45/day or a sponsorship declaration). Must be stamped by the branch.',
    descriptionTr:
        'Yeterli fon gösteren son 3 aylık banka hesap dökümleri (Almanya, günlük yaklaşık 45 € veya finansal garanti belgesi talep eder). Şube tarafından mühürlenmiş olmalıdır.',
    descriptionAr:
        'كشوف حسابات بنكية للأشهر الثلاثة الأخيرة تُظهر أموالًا كافية (تطلب ألمانيا ما يقارب 45 يورو يوميًا أو إقرار كفالة). يجب أن يكون مختومًا من الفرع.',
    isRequired: true,
    category: 'financial',
  ),
  DocumentRequirement(
    id: 'schengen_de_employment_letter',
    nameEn: 'Employment Letter / Proof of Occupation',
    nameTr: 'Çalışma Belgesi / Meslek Kanıtı',
    nameAr: 'خطاب العمل / إثبات المهنة',
    descriptionEn:
        'Official letter from employer stating position, salary, leave approval, and return-to-work date. Self-employed applicants must provide a trade registry certificate (ticaret sicil gazetesi) and tax records.',
    descriptionTr:
        'İşverenden; pozisyon, maaş, izin onayı ve işe dönüş tarihini belirten resmi mektup. Serbest meslek sahipleri ticaret sicil gazetesi ve vergi kayıtları sunmalıdır.',
    descriptionAr:
        'خطاب رسمي من صاحب العمل يوضح المنصب والمرتب والإجازة المعتمدة وتاريخ العودة للعمل. يجب على المتقدمين العاملين لحسابهم الخاص تقديم شهادة السجل التجاري (ticaret sicil gazetesi) والسجلات الضريبية.',
    isRequired: true,
    category: 'employment',
  ),
  DocumentRequirement(
    id: 'schengen_de_anmeldung_host',
    nameEn: 'Host\'s Anmeldung (If Staying with Host)',
    nameTr: 'Ev Sahibinin Anmeldung\'u (Ev Sahibinde Konaklıyorsa)',
    nameAr: 'Anmeldung الخاص بالمضيف (إذا كنت تقيم مع مضيف)',
    descriptionEn:
        'If staying with a host in Germany, provide a copy of the host\'s official German address registration document (Anmeldebescheinigung) and a formal invitation letter (Verpflichtungserklärung if applicable).',
    descriptionTr:
        'Almanya\'da bir ev sahibinde konaklıyorsanız, ev sahibinin resmi Alman adres kayıt belgesinin (Anmeldebescheinigung) kopyasını ve resmi davet mektubunu (geçerliyse Verpflichtungserklärung) sunun.',
    descriptionAr:
        'إذا كنت ستقيم مع مضيف في ألمانيا، قدِّم نسخة من وثيقة تسجيل العنوان الرسمي الألماني للمضيف (Anmeldebescheinigung) وخطاب دعوة رسمي (Verpflichtungserklärung إذا كان منطبقًا).',
    isRequired: false, // situational: only if staying with a host
    category: 'other',
  ),
];

// ---------------------------------------------------------------------------
// Schengen — France (FR)
// Source: French Embassy Ankara, tr.ambafrance.org, VFS Global  (verified 2026-05-26)
// ---------------------------------------------------------------------------

const _schengenFrDocuments = <DocumentRequirement>[
  DocumentRequirement(
    id: 'schengen_fr_passport',
    nameEn: 'Valid Passport',
    nameTr: 'Geçerli Pasaport',
    nameAr: 'جواز سفر ساري المفعول',
    descriptionEn:
        'Turkish biometric passport issued within the last 10 years, valid for at least 3 months beyond the intended return date, with at least 2 blank visa pages. All previous passports must be submitted.',
    descriptionTr:
        'Son 10 yıl içinde düzenlenmiş, planlanan dönüş tarihinden en az 3 ay sonrasına kadar geçerli ve en az 2 boş vize sayfası olan Türk biyometrik pasaportu. Tüm eski pasaportlar da teslim edilmelidir.',
    descriptionAr:
        'جواز سفر تركي بيومتري صادر خلال السنوات العشر الماضية، صالح لمدة لا تقل عن 3 أشهر بعد تاريخ العودة المقصودة، مع وجود صفحتين فارغتين للتأشيرة. يجب تسليم جميع جوازات السفر السابقة.',
    isRequired: true,
    category: 'identity',
  ),
  DocumentRequirement(
    id: 'schengen_fr_application_form',
    nameEn: 'Schengen Visa Application Form',
    nameTr: 'Schengen Vize Başvuru Formu',
    nameAr: 'نموذج طلب تأشيرة شنغن',
    descriptionEn:
        'Completed and signed Schengen visa application form, submitted through the VFS France Turkey application centre or France-Visas online portal (france-visas.gouv.fr).',
    descriptionTr:
        'VFS France Türkiye başvuru merkezi veya France-Visas çevrimiçi portalı (france-visas.gouv.fr) üzerinden gönderilen, tamamlanmış ve imzalanmış Schengen vize başvuru formu.',
    descriptionAr:
        'نموذج طلب تأشيرة شنغن مكتمل الملء وموقَّع، مقدَّم عبر مركز طلبات VFS France في تركيا أو بوابة France-Visas الإلكترونية (france-visas.gouv.fr).',
    isRequired: true,
    category: 'form',
  ),
  DocumentRequirement(
    id: 'schengen_fr_photo',
    nameEn: 'Schengen Visa Photo (35×45 mm)',
    nameTr: 'Schengen Vize Fotoğrafı (35×45 mm)',
    nameAr: 'صورة تأشيرة شنغن (35×45 ملم)',
    descriptionEn:
        'Two identical colour photographs taken within the last 6 months: 35×45 mm, light background, neutral expression, no glasses, face must cover 70–80% of frame.',
    descriptionTr:
        'Son 6 ay içinde çekilmiş iki özdeş renkli fotoğraf: 35×45 mm, açık arka plan, nötr ifade, gözlüksüz, yüz çerçevenin %70–80\'ini kaplamalıdır.',
    descriptionAr:
        'صورتان ملونتان متطابقتان التُقطتا خلال الأشهر الستة الماضية: 35×45 ملم، خلفية فاتحة، تعبير محايد، بدون نظارات، الوجه يغطي 70-80% من الإطار.',
    isRequired: true,
    category: 'identity',
  ),
  DocumentRequirement(
    id: 'schengen_fr_travel_insurance',
    nameEn: 'Travel Medical Insurance (min. €30,000)',
    nameTr: 'Seyahat Sağlık Sigortası (min. 30.000 €)',
    nameAr: 'تأمين طبي للسفر (بحد أدنى 30,000 يورو)',
    descriptionEn:
        'Travel insurance covering all Schengen countries for the entire trip with minimum €30,000 medical and repatriation coverage. French embassy requires the policy to be valid for both France and all other Schengen states.',
    descriptionTr:
        'Tüm seyahat için tüm Schengen ülkelerini kapsayan, minimum 30.000 € tıbbi ve tahliye teminatı olan seyahat sigortası. Fransız büyükelçiliği, poliçenin hem Fransa hem de diğer tüm Schengen devletleri için geçerli olmasını zorunlu kılar.',
    descriptionAr:
        'تأمين سفر يغطي جميع دول شنغن طوال الرحلة بتغطية طبية وترحيل لا تقل عن 30,000 يورو. تشترط السفارة الفرنسية أن تكون الوثيقة سارية لكل من فرنسا وجميع دول شنغن الأخرى.',
    isRequired: true,
    category: 'insurance',
  ),
  DocumentRequirement(
    id: 'schengen_fr_flight_reservation',
    nameEn: 'Round-Trip Flight Reservation',
    nameTr: 'Gidiş-Dönüş Uçuş Rezervasyonu',
    nameAr: 'حجز رحلة ذهاب وإياب',
    descriptionEn:
        'Confirmed round-trip flight reservation showing travel dates. A booking confirmation is sufficient — do not purchase tickets before visa approval.',
    descriptionTr:
        'Seyahat tarihlerini gösteren onaylı gidiş-dönüş uçuş rezervasyonu. Rezervasyon onayı yeterlidir — vize onaylanmadan önce bilet satın almayın.',
    descriptionAr:
        'حجز رحلة ذهاب وإياب مؤكد يُظهر تواريخ السفر. يكفي تأكيد الحجز — لا تشتري التذاكر قبل الموافقة على التأشيرة.',
    isRequired: true,
    category: 'travel',
  ),
  DocumentRequirement(
    id: 'schengen_fr_accommodation',
    nameEn: 'Accommodation Proof',
    nameTr: 'Konaklama Kanıtı',
    nameAr: 'إثبات الإقامة',
    descriptionEn:
        'Hotel reservations for all nights in France (and other Schengen countries if applicable), or an Attestation d\'accueil (official hosting certificate) from a French host, obtained from the local mairie (town hall).',
    descriptionTr:
        'Fransa\'daki (ve varsa diğer Schengen ülkelerindeki) tüm geceler için otel rezervasyonları veya yerel belediye (mairie) tarafından düzenlenen Fransız ev sahibinin Attestation d\'accueil (resmi ev sahipliği sertifikası).',
    descriptionAr:
        'حجوزات فندقية لجميع الليالي في فرنسا (وغيرها من دول شنغن إذا ينطبق)، أو Attestation d\'accueil (شهادة استضافة رسمية) من مضيف فرنسي، يتم الحصول عليها من mairie المحلية (مبنى البلدية).',
    isRequired: true,
    category: 'travel',
  ),
  DocumentRequirement(
    id: 'schengen_fr_bank_statement',
    nameEn: 'Bank Statement (Last 3 Months)',
    nameTr: 'Banka Hesap Dökümü (Son 3 Ay)',
    nameAr: 'كشف حساب بنكي (آخر 3 أشهر)',
    descriptionEn:
        'Bank statements for the last 3 months showing sufficient daily funds (France requires approximately €65/day). Must be stamped and signed by the bank branch.',
    descriptionTr:
        'Yeterli günlük fon gösteren son 3 aylık banka hesap dökümleri (Fransa, günlük yaklaşık 65 € talep eder). Banka şubesi tarafından mühürlenmiş ve imzalanmış olmalıdır.',
    descriptionAr:
        'كشوف حسابات بنكية للأشهر الثلاثة الأخيرة تُظهر أموالًا كافية يوميًا (تطلب فرنسا ما يقارب 65 يورو يوميًا). يجب أن تكون مختومة وموقعة من فرع البنك.',
    isRequired: true,
    category: 'financial',
  ),
  DocumentRequirement(
    id: 'schengen_fr_employment_letter',
    nameEn: 'Employment Letter / Proof of Occupation',
    nameTr: 'Çalışma Belgesi / Meslek Kanıtı',
    nameAr: 'خطاب العمل / إثبات المهنة',
    descriptionEn:
        'Official letter from employer on company letterhead, or for self-employed applicants, a Kefalet Belgesi (guarantee document) or trade registry certificate.',
    descriptionTr:
        'İşverenden şirket antetli kağıda resmi mektup; serbest meslek sahipleri için kefalet belgesi veya ticaret sicil gazetesi.',
    descriptionAr:
        'خطاب رسمي من صاحب العمل على ورق الشركة ذي الرأسية، أو بالنسبة للمتقدمين العاملين لحسابهم الخاص، وثيقة ضمان (Kefalet Belgesi) أو شهادة السجل التجاري.',
    isRequired: true,
    category: 'employment',
  ),
  DocumentRequirement(
    id: 'schengen_fr_attestation_accueil',
    nameEn: 'Attestation d\'Accueil (If Staying with Host)',
    nameTr: 'Attestation d\'Accueil (Ev Sahibinde Kalıyorsa)',
    nameAr: 'Attestation d\'Accueil (إذا كنت تقيم مع مضيف)',
    descriptionEn:
        'Official hosting declaration obtained by your French host from the mairie (town hall) of their city. Required when staying in a private residence in France.',
    descriptionTr:
        'Fransız ev sahibinizin yaşadığı şehrin belediyesinden (mairie) aldığı resmi ev sahipliği bildirimi. Fransa\'da özel bir konutta konaklanacaksa gereklidir.',
    descriptionAr:
        'إعلان استضافة رسمي يحصل عليه مضيفك الفرنسي من مبنى بلدية (mairie) مدينته. مطلوب عند الإقامة في مسكن خاص في فرنسا.',
    isRequired: false, // situational: only when staying with private host
    category: 'other',
  ),
];

// ---------------------------------------------------------------------------
// Schengen — Netherlands (NL)
// Source: Netherlands Consulate Istanbul, netherlandsworldwide.nl, VFS Global  (verified 2026-05-26)
// ---------------------------------------------------------------------------

const _schengenNlDocuments = <DocumentRequirement>[
  DocumentRequirement(
    id: 'schengen_nl_passport',
    nameEn: 'Valid Passport',
    nameTr: 'Geçerli Pasaport',
    nameAr: 'جواز سفر ساري المفعول',
    descriptionEn:
        'Turkish biometric passport issued within the last 10 years, valid for at least 3 months beyond the intended return date, with at least 2 blank visa pages. All previous passports must be submitted.',
    descriptionTr:
        'Son 10 yıl içinde düzenlenmiş, planlanan dönüş tarihinden en az 3 ay sonrasına kadar geçerli ve en az 2 boş vize sayfası olan Türk biyometrik pasaportu. Tüm eski pasaportlar teslim edilmelidir.',
    descriptionAr:
        'جواز سفر تركي بيومتري صادر خلال السنوات العشر الماضية، صالح لمدة لا تقل عن 3 أشهر بعد تاريخ العودة المقصودة، مع صفحتين فارغتين للتأشيرة. يجب تسليم جميع جوازات السفر السابقة.',
    isRequired: true,
    category: 'identity',
  ),
  DocumentRequirement(
    id: 'schengen_nl_application_form',
    nameEn: 'Schengen Visa Application Form',
    nameTr: 'Schengen Vize Başvuru Formu',
    nameAr: 'نموذج طلب تأشيرة شنغن',
    descriptionEn:
        'Completed and signed Schengen visa application form, submitted via VFS Global Netherlands Turkey application centres in Istanbul, Ankara, or Izmir.',
    descriptionTr:
        'İstanbul, Ankara veya İzmir\'deki VFS Global Hollanda Türkiye başvuru merkezleri aracılığıyla gönderilen, tamamlanmış ve imzalanmış Schengen vize başvuru formu.',
    descriptionAr:
        'نموذج طلب تأشيرة شنغن مكتمل الملء وموقَّع، مقدَّم عبر مراكز طلبات VFS Global هولندا في تركيا في إسطنبول أو أنقرة أو إزمير.',
    isRequired: true,
    category: 'form',
  ),
  DocumentRequirement(
    id: 'schengen_nl_photo',
    nameEn: 'Schengen Visa Photo (35×45 mm)',
    nameTr: 'Schengen Vize Fotoğrafı (35×45 mm)',
    nameAr: 'صورة تأشيرة شنغن (35×45 ملم)',
    descriptionEn:
        'Two identical colour photographs taken within the last 6 months: 35×45 mm, white or light grey background, neutral expression, no glasses, face clearly visible.',
    descriptionTr:
        'Son 6 ay içinde çekilmiş iki özdeş renkli fotoğraf: 35×45 mm, beyaz veya açık gri arka plan, nötr ifade, gözlüksüz, yüz net görünmelidir.',
    descriptionAr:
        'صورتان ملونتان متطابقتان التُقطتا خلال الأشهر الستة الماضية: 35×45 ملم، خلفية بيضاء أو رمادية فاتحة، تعبير محايد، بدون نظارات، الوجه مرئي بوضوح.',
    isRequired: true,
    category: 'identity',
  ),
  DocumentRequirement(
    id: 'schengen_nl_travel_insurance',
    nameEn: 'Travel Medical Insurance (min. €30,000)',
    nameTr: 'Seyahat Sağlık Sigortası (min. 30.000 €)',
    nameAr: 'تأمين طبي للسفر (بحد أدنى 30,000 يورو)',
    descriptionEn:
        'Travel insurance covering all Schengen countries for the entire trip duration with a minimum of €30,000 coverage for medical treatment and repatriation.',
    descriptionTr:
        'Tüm seyahat süresi boyunca tüm Schengen ülkelerini kapsayan, tıbbi tedavi ve tahliye için minimum 30.000 € teminatlı seyahat sigortası.',
    descriptionAr:
        'تأمين سفر يغطي جميع دول شنغن طوال مدة الرحلة بتغطية لا تقل عن 30,000 يورو للعلاج الطبي والترحيل.',
    isRequired: true,
    category: 'insurance',
  ),
  DocumentRequirement(
    id: 'schengen_nl_flight_reservation',
    nameEn: 'Round-Trip Flight Reservation',
    nameTr: 'Gidiş-Dönüş Uçuş Rezervasyonu',
    nameAr: 'حجز رحلة ذهاب وإياب',
    descriptionEn:
        'Confirmed round-trip flight reservation with entry and exit dates. A booking confirmation is sufficient — do not purchase tickets before visa approval.',
    descriptionTr:
        'Giriş ve çıkış tarihlerini gösteren onaylı gidiş-dönüş uçuş rezervasyonu. Rezervasyon onayı yeterlidir — vize onaylanmadan önce bilet satın almayın.',
    descriptionAr:
        'حجز رحلة ذهاب وإياب مؤكد مع تواريخ الدخول والخروج. يكفي تأكيد الحجز — لا تشتري التذاكر قبل الموافقة على التأشيرة.',
    isRequired: true,
    category: 'travel',
  ),
  DocumentRequirement(
    id: 'schengen_nl_accommodation',
    nameEn: 'Accommodation Proof',
    nameTr: 'Konaklama Kanıtı',
    nameAr: 'إثبات الإقامة',
    descriptionEn:
        'Hotel reservations for all nights in the Netherlands (and other Schengen countries), or a signed invitation letter from a Dutch host including a copy of their residence permit or passport.',
    descriptionTr:
        'Hollanda\'daki (ve diğer Schengen ülkelerindeki) tüm geceler için otel rezervasyonları veya ikamet izni ya da pasaport kopyası eklenmiş Hollandalı ev sahibinden imzalı davet mektubu.',
    descriptionAr:
        'حجوزات فندقية لجميع الليالي في هولندا (وغيرها من دول شنغن)، أو خطاب دعوة موقَّع من مضيف هولندي يتضمن نسخة من تصريح الإقامة أو جواز السفر.',
    isRequired: true,
    category: 'travel',
  ),
  DocumentRequirement(
    id: 'schengen_nl_bank_statement',
    nameEn: 'Bank Statement (Last 3 Months)',
    nameTr: 'Banka Hesap Dökümü (Son 3 Ay)',
    nameAr: 'كشف حساب بنكي (آخر 3 أشهر)',
    descriptionEn:
        'Bank statements for the last 3 months demonstrating sufficient funds (approximately €34/day minimum for the Netherlands). Must be stamped and signed by the branch.',
    descriptionTr:
        'Yeterli fon gösteren son 3 aylık banka hesap dökümleri (Hollanda için günlük minimum yaklaşık 34 €). Şube tarafından mühürlenmiş ve imzalanmış olmalıdır.',
    descriptionAr:
        'كشوف حسابات بنكية للأشهر الثلاثة الأخيرة تُثبت توافر أموال كافية (ما يقارب 34 يورو في اليوم كحد أدنى لهولندا). يجب أن تكون مختومة وموقعة من الفرع.',
    isRequired: true,
    category: 'financial',
  ),
  DocumentRequirement(
    id: 'schengen_nl_employment_letter',
    nameEn: 'Employment Letter / Proof of Occupation',
    nameTr: 'Çalışma Belgesi / Meslek Kanıtı',
    nameAr: 'خطاب العمل / إثبات المهنة',
    descriptionEn:
        'Official letter from employer on company letterhead, stating position, salary, length of employment, and approved leave. Self-employed: trade registry certificate (ticaret sicil gazetesi) and tax declaration.',
    descriptionTr:
        'İşverenden şirket antetli kağıda; pozisyon, maaş, çalışma süresi ve onaylı izni belirten resmi mektup. Serbest meslek sahipleri: ticaret sicil gazetesi ve vergi beyannamesi.',
    descriptionAr:
        'خطاب رسمي من صاحب العمل على ورق الشركة ذي الرأسية، يوضح المنصب والمرتب ومدة العمل والإجازة المعتمدة. المتقدمون العاملون لحسابهم الخاص: شهادة السجل التجاري والإقرار الضريبي.',
    isRequired: true,
    category: 'employment',
  ),
];

// ---------------------------------------------------------------------------
// Schengen — Base / Common List (applies to all other 24 Schengen countries)
// Countries: AT, BE, CH, CZ, DK, EE, ES, FI, GR, HR, HU, IS, IT, LI, LT,
//            LU, LV, MT, NO, PL, PT, SE, SI, SK
// Source: EU Schengen Visa Code (Regulation (EC) No 810/2009)  (verified 2026-05-26)
// Note: Individual countries may add specific requirements — applicants should
//       check the specific embassy or VFS Global page for their destination country.
// ---------------------------------------------------------------------------

const _schengenBaseDocuments = <DocumentRequirement>[
  DocumentRequirement(
    id: 'schengen_base_passport',
    nameEn: 'Valid Passport',
    nameTr: 'Geçerli Pasaport',
    nameAr: 'جواز سفر ساري المفعول',
    descriptionEn:
        'Turkish biometric passport issued within the last 10 years, valid for at least 3 months beyond the intended return date, with at least 2 blank visa pages. Previous passports showing travel history should also be submitted.',
    descriptionTr:
        'Son 10 yıl içinde düzenlenmiş, planlanan dönüş tarihinden en az 3 ay sonrasına kadar geçerli ve en az 2 boş vize sayfası olan Türk biyometrik pasaportu. Seyahat geçmişini gösteren eski pasaportlar da teslim edilmelidir.',
    descriptionAr:
        'جواز سفر تركي بيومتري صادر خلال السنوات العشر الماضية، صالح لمدة لا تقل عن 3 أشهر بعد تاريخ العودة المقصودة، مع صفحتين فارغتين للتأشيرة. يُنصح بتسليم جوازات السفر السابقة التي تُظهر تاريخ السفر أيضًا.',
    isRequired: true,
    category: 'identity',
  ),
  DocumentRequirement(
    id: 'schengen_base_application_form',
    nameEn: 'Schengen Visa Application Form',
    nameTr: 'Schengen Vize Başvuru Formu',
    nameAr: 'نموذج طلب تأشيرة شنغن',
    descriptionEn:
        'Completed and signed uniform Schengen visa application form, submitted via the relevant embassy or VFS Global application centre in Turkey.',
    descriptionTr:
        'İlgili büyükelçilik veya Türkiye\'deki VFS Global başvuru merkezi aracılığıyla gönderilen, tamamlanmış ve imzalanmış standart Schengen vize başvuru formu.',
    descriptionAr:
        'نموذج طلب تأشيرة شنغن الموحَّد مكتمل الملء وموقَّع، مقدَّم عبر السفارة المعنية أو مركز طلبات VFS Global في تركيا.',
    isRequired: true,
    category: 'form',
  ),
  DocumentRequirement(
    id: 'schengen_base_photo',
    nameEn: 'Schengen Visa Photo (35×45 mm)',
    nameTr: 'Schengen Vize Fotoğrafı (35×45 mm)',
    nameAr: 'صورة تأشيرة شنغن (35×45 ملم)',
    descriptionEn:
        'Two identical recent colour photographs: 35×45 mm, taken within the last 6 months, light background, neutral expression, no glasses, face covers 70–80% of frame.',
    descriptionTr:
        'Son 6 ay içinde çekilmiş iki özdeş güncel renkli fotoğraf: 35×45 mm, açık arka plan, nötr ifade, gözlüksüz, yüz çerçevenin %70–80\'ini kaplamalıdır.',
    descriptionAr:
        'صورتان ملونتان حديثتان متطابقتان: 35×45 ملم، التُقطتا خلال الأشهر الستة الماضية، خلفية فاتحة، تعبير محايد، بدون نظارات، الوجه يغطي 70-80% من الإطار.',
    isRequired: true,
    category: 'identity',
  ),
  DocumentRequirement(
    id: 'schengen_base_travel_insurance',
    nameEn: 'Travel Medical Insurance (min. €30,000)',
    nameTr: 'Seyahat Sağlık Sigortası (min. 30.000 €)',
    nameAr: 'تأمين طبي للسفر (بحد أدنى 30,000 يورو)',
    descriptionEn:
        'Mandatory travel health insurance covering all Schengen member states for the entire trip duration, with a minimum coverage of €30,000 for medical emergencies, hospitalisation, and repatriation.',
    descriptionTr:
        'Tüm seyahat süresi boyunca tüm Schengen üye devletlerini kapsayan, tıbbi acil durumlar, hastaneye yatış ve tahliye için minimum 30.000 € teminatlı zorunlu seyahat sağlık sigortası.',
    descriptionAr:
        'تأمين صحي للسفر إلزامي يغطي جميع الدول الأعضاء في شنغن طوال مدة الرحلة بأكملها، بتغطية لا تقل عن 30,000 يورو للطوارئ الطبية والاستشفاء والترحيل.',
    isRequired: true,
    category: 'insurance',
  ),
  DocumentRequirement(
    id: 'schengen_base_flight_reservation',
    nameEn: 'Round-Trip Flight Reservation',
    nameTr: 'Gidiş-Dönüş Uçuş Rezervasyonu',
    nameAr: 'حجز رحلة ذهاب وإياب',
    descriptionEn:
        'Confirmed round-trip flight or travel reservation showing entry and exit dates within the Schengen area. A booking confirmation is sufficient — do not purchase tickets before visa approval.',
    descriptionTr:
        'Schengen alanına giriş ve çıkış tarihlerini gösteren onaylı gidiş-dönüş uçuş veya seyahat rezervasyonu. Rezervasyon onayı yeterlidir — vize onaylanmadan önce bilet satın almayın.',
    descriptionAr:
        'حجز رحلة ذهاب وإياب أو سفر مؤكد يُظهر تواريخ الدخول والخروج إلى منطقة شنغن. يكفي تأكيد الحجز — لا تشتري التذاكر قبل الموافقة على التأشيرة.',
    isRequired: true,
    category: 'travel',
  ),
  DocumentRequirement(
    id: 'schengen_base_accommodation',
    nameEn: 'Accommodation Proof',
    nameTr: 'Konaklama Kanıtı',
    nameAr: 'إثبات الإقامة',
    descriptionEn:
        'Hotel reservations or accommodation bookings for all nights of the stay, or an invitation letter from a host in the destination country with proof of their residency status.',
    descriptionTr:
        'Konaklamanın tüm geceleri için otel rezervasyonları veya konaklama rezervasyonları veya hedef ülkedeki ev sahibinden ikamet statüsü kanıtıyla birlikte davet mektubu.',
    descriptionAr:
        'حجوزات فندقية أو حجوزات إقامة لجميع ليالي الإقامة، أو خطاب دعوة من مضيف في الدولة الوجهة مع إثبات وضعه كمقيم.',
    isRequired: true,
    category: 'travel',
  ),
  DocumentRequirement(
    id: 'schengen_base_bank_statement',
    nameEn: 'Bank Statement (Last 3 Months)',
    nameTr: 'Banka Hesap Dökümü (Son 3 Ay)',
    nameAr: 'كشف حساب بنكي (آخر 3 أشهر)',
    descriptionEn:
        'Bank statements for the last 3 months demonstrating sufficient daily funds (EU guideline: approximately €50–65/day, varying by country). Must be stamped and signed at a bank branch.',
    descriptionTr:
        'Yeterli günlük fon gösteren son 3 aylık banka hesap dökümleri (AB kılavuzu: ülkeye göre değişen günlük yaklaşık 50–65 €). Bir banka şubesinde mühürlenmiş ve imzalanmış olmalıdır.',
    descriptionAr:
        'كشوف حسابات بنكية للأشهر الثلاثة الأخيرة تُثبت توافر أموال يومية كافية (المبدأ التوجيهي للاتحاد الأوروبي: ما يقارب 50-65 يورو يوميًا، يتفاوت حسب البلد). يجب أن تكون مختومة وموقعة في فرع البنك.',
    isRequired: true,
    category: 'financial',
  ),
  DocumentRequirement(
    id: 'schengen_base_employment_letter',
    nameEn: 'Employment Letter / Proof of Occupation',
    nameTr: 'Çalışma Belgesi / Meslek Kanıtı',
    nameAr: 'خطاب العمل / إثبات المهنة',
    descriptionEn:
        'Official letter from employer on company letterhead stating position, salary, leave approval, and expected return to work. Self-employed applicants must submit a trade registry certificate and recent tax filings.',
    descriptionTr:
        'İşverenden şirket antetli kağıda; pozisyon, maaş, izin onayı ve beklenen işe dönüş tarihini belirten resmi mektup. Serbest meslek sahipleri ticaret sicil gazetesi ve son vergi beyannameleri sunmalıdır.',
    descriptionAr:
        'خطاب رسمي من صاحب العمل على ورق الشركة ذي الرأسية يوضح المنصب والمرتب والإجازة المعتمدة وتاريخ العودة المتوقع للعمل. يجب على المتقدمين العاملين لحسابهم الخاص تقديم شهادة السجل التجاري وآخر الإقرارات الضريبية.',
    isRequired: true,
    category: 'employment',
  ),
  DocumentRequirement(
    id: 'schengen_base_cover_letter',
    nameEn: 'Cover Letter / Purpose of Visit',
    nameTr: 'Ön Yazı / Ziyaret Amacı',
    nameAr: 'خطاب الغلاف / غرض الزيارة',
    descriptionEn:
        'A personal cover letter explaining the purpose and itinerary of the trip, why you will return to Turkey, and your ties to Turkey (family, property, employment).',
    descriptionTr:
        'Seyahatin amacını ve güzergahını, Türkiye\'ye neden döneceğinizi ve Türkiye ile bağlarınızı (aile, mülk, iş) açıklayan kişisel ön yazı.',
    descriptionAr:
        'خطاب غلاف شخصي يشرح غرض الرحلة وخط سيرها، ولماذا ستعود إلى تركيا، وروابطك بتركيا (العائلة والعقارات والعمل).',
    isRequired: false, // strongly recommended; some embassies require it
    category: 'other',
  ),
];

// ---------------------------------------------------------------------------
// Master list
// ---------------------------------------------------------------------------

const List<VisaRequirement> visaRequirements = <VisaRequirement>[
  VisaRequirement(
    visaTypeId: 'us_b1b2',
    nameEn: 'US Tourist / Business Visa (B1/B2)',
    nameTr: 'ABD Turist / İş Vizesi (B1/B2)',
    nameAr: 'تأشيرة سياحية / عمل أمريكية (B1/B2)',
    documents: _usB1B2Documents,
  ),
  VisaRequirement(
    visaTypeId: 'us_f1',
    nameEn: 'US Student Visa (F-1)',
    nameTr: 'ABD Öğrenci Vizesi (F-1)',
    nameAr: 'تأشيرة الطالب الأمريكية (F-1)',
    documents: _usF1Documents,
  ),
  VisaRequirement(
    visaTypeId: 'uk_visitor',
    nameEn: 'UK Standard Visitor Visa',
    nameTr: 'İngiltere Standart Ziyaretçi Vizesi',
    nameAr: 'تأشيرة الزيارة القياسية للمملكة المتحدة',
    documents: _ukVisitorDocuments,
  ),
  VisaRequirement(
    visaTypeId: 'schengen_de',
    nameEn: 'Schengen Visa — Germany',
    nameTr: 'Schengen Vizesi — Almanya',
    nameAr: 'تأشيرة شنغن — ألمانيا',
    documents: _schengenDeDocuments,
  ),
  VisaRequirement(
    visaTypeId: 'schengen_fr',
    nameEn: 'Schengen Visa — France',
    nameTr: 'Schengen Vizesi — Fransa',
    nameAr: 'تأشيرة شنغن — فرنسا',
    documents: _schengenFrDocuments,
  ),
  VisaRequirement(
    visaTypeId: 'schengen_nl',
    nameEn: 'Schengen Visa — Netherlands',
    nameTr: 'Schengen Vizesi — Hollanda',
    nameAr: 'تأشيرة شنغن — هولندا',
    documents: _schengenNlDocuments,
  ),
  // The following 24 Schengen countries share the base document list.
  // Individual embassy pages should be checked for any country-specific additions.
  // TODO: Add country-specific documents for each entry as they are identified.
  VisaRequirement(
    visaTypeId: 'schengen_at',
    nameEn: 'Schengen Visa — Austria',
    nameTr: 'Schengen Vizesi — Avusturya',
    nameAr: 'تأشيرة شنغن — النمسا',
    documents: _schengenBaseDocuments,
  ),
  VisaRequirement(
    visaTypeId: 'schengen_be',
    nameEn: 'Schengen Visa — Belgium',
    nameTr: 'Schengen Vizesi — Belçika',
    nameAr: 'تأشيرة شنغن — بلجيكا',
    documents: _schengenBaseDocuments,
  ),
  VisaRequirement(
    visaTypeId: 'schengen_ch',
    nameEn: 'Schengen Visa — Switzerland',
    nameTr: 'Schengen Vizesi — İsviçre',
    nameAr: 'تأشيرة شنغن — سويسرا',
    documents: _schengenBaseDocuments,
  ),
  VisaRequirement(
    visaTypeId: 'schengen_cz',
    nameEn: 'Schengen Visa — Czech Republic',
    nameTr: 'Schengen Vizesi — Çek Cumhuriyeti',
    nameAr: 'تأشيرة شنغن — جمهورية التشيك',
    documents: _schengenBaseDocuments,
  ),
  VisaRequirement(
    visaTypeId: 'schengen_dk',
    nameEn: 'Schengen Visa — Denmark',
    nameTr: 'Schengen Vizesi — Danimarka',
    nameAr: 'تأشيرة شنغن — الدنمارك',
    documents: _schengenBaseDocuments,
  ),
  VisaRequirement(
    visaTypeId: 'schengen_ee',
    nameEn: 'Schengen Visa — Estonia',
    nameTr: 'Schengen Vizesi — Estonya',
    nameAr: 'تأشيرة شنغن — إستونيا',
    documents: _schengenBaseDocuments,
  ),
  VisaRequirement(
    visaTypeId: 'schengen_es',
    nameEn: 'Schengen Visa — Spain',
    nameTr: 'Schengen Vizesi — İspanya',
    nameAr: 'تأشيرة شنغن — إسبانيا',
    documents: _schengenBaseDocuments,
  ),
  VisaRequirement(
    visaTypeId: 'schengen_fi',
    nameEn: 'Schengen Visa — Finland',
    nameTr: 'Schengen Vizesi — Finlandiya',
    nameAr: 'تأشيرة شنغن — فنلندا',
    documents: _schengenBaseDocuments,
  ),
  VisaRequirement(
    visaTypeId: 'schengen_gr',
    nameEn: 'Schengen Visa — Greece',
    nameTr: 'Schengen Vizesi — Yunanistan',
    nameAr: 'تأشيرة شنغن — اليونان',
    documents: _schengenBaseDocuments,
  ),
  VisaRequirement(
    visaTypeId: 'schengen_hr',
    nameEn: 'Schengen Visa — Croatia',
    nameTr: 'Schengen Vizesi — Hırvatistan',
    nameAr: 'تأشيرة شنغن — كرواتيا',
    documents: _schengenBaseDocuments,
  ),
  VisaRequirement(
    visaTypeId: 'schengen_hu',
    nameEn: 'Schengen Visa — Hungary',
    nameTr: 'Schengen Vizesi — Macaristan',
    nameAr: 'تأشيرة شنغن — المجر',
    documents: _schengenBaseDocuments,
  ),
  VisaRequirement(
    visaTypeId: 'schengen_is',
    nameEn: 'Schengen Visa — Iceland',
    nameTr: 'Schengen Vizesi — İzlanda',
    nameAr: 'تأشيرة شنغن — آيسلندا',
    documents: _schengenBaseDocuments,
  ),
  VisaRequirement(
    visaTypeId: 'schengen_it',
    nameEn: 'Schengen Visa — Italy',
    nameTr: 'Schengen Vizesi — İtalya',
    nameAr: 'تأشيرة شنغن — إيطاليا',
    documents: _schengenBaseDocuments,
  ),
  VisaRequirement(
    visaTypeId: 'schengen_li',
    nameEn: 'Schengen Visa — Liechtenstein',
    nameTr: 'Schengen Vizesi — Lihtenştayn',
    nameAr: 'تأشيرة شنغن — ليختنشتاين',
    documents: _schengenBaseDocuments,
  ),
  VisaRequirement(
    visaTypeId: 'schengen_lt',
    nameEn: 'Schengen Visa — Lithuania',
    nameTr: 'Schengen Vizesi — Litvanya',
    nameAr: 'تأشيرة شنغن — ليتوانيا',
    documents: _schengenBaseDocuments,
  ),
  VisaRequirement(
    visaTypeId: 'schengen_lu',
    nameEn: 'Schengen Visa — Luxembourg',
    nameTr: 'Schengen Vizesi — Lüksemburg',
    nameAr: 'تأشيرة شنغن — لوكسمبورغ',
    documents: _schengenBaseDocuments,
  ),
  VisaRequirement(
    visaTypeId: 'schengen_lv',
    nameEn: 'Schengen Visa — Latvia',
    nameTr: 'Schengen Vizesi — Letonya',
    nameAr: 'تأشيرة شنغن — لاتفيا',
    documents: _schengenBaseDocuments,
  ),
  VisaRequirement(
    visaTypeId: 'schengen_mt',
    nameEn: 'Schengen Visa — Malta',
    nameTr: 'Schengen Vizesi — Malta',
    nameAr: 'تأشيرة شنغن — مالطا',
    documents: _schengenBaseDocuments,
  ),
  VisaRequirement(
    visaTypeId: 'schengen_no',
    nameEn: 'Schengen Visa — Norway',
    nameTr: 'Schengen Vizesi — Norveç',
    nameAr: 'تأشيرة شنغن — النرويج',
    documents: _schengenBaseDocuments,
  ),
  VisaRequirement(
    visaTypeId: 'schengen_pl',
    nameEn: 'Schengen Visa — Poland',
    nameTr: 'Schengen Vizesi — Polonya',
    nameAr: 'تأشيرة شنغن — بولندا',
    documents: _schengenBaseDocuments,
  ),
  VisaRequirement(
    visaTypeId: 'schengen_pt',
    nameEn: 'Schengen Visa — Portugal',
    nameTr: 'Schengen Vizesi — Portekiz',
    nameAr: 'تأشيرة شنغن — البرتغال',
    documents: _schengenBaseDocuments,
  ),
  VisaRequirement(
    visaTypeId: 'schengen_se',
    nameEn: 'Schengen Visa — Sweden',
    nameTr: 'Schengen Vizesi — İsveç',
    nameAr: 'تأشيرة شنغن — السويد',
    documents: _schengenBaseDocuments,
  ),
  VisaRequirement(
    visaTypeId: 'schengen_si',
    nameEn: 'Schengen Visa — Slovenia',
    nameTr: 'Schengen Vizesi — Slovenya',
    nameAr: 'تأشيرة شنغن — سلوفينيا',
    documents: _schengenBaseDocuments,
  ),
  VisaRequirement(
    visaTypeId: 'schengen_sk',
    nameEn: 'Schengen Visa — Slovakia',
    nameTr: 'Schengen Vizesi — Slovakya',
    nameAr: 'تأشيرة شنغن — سلوفاكيا',
    documents: _schengenBaseDocuments,
  ),
];
