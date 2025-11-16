import '../models/biome_model.dart';

final List<Biome> biomes = [
  Biome(
    title: 'الغابة',
    emoji: '🌲',
    description: 'منطقة الغابة الخضراء المليئة بالحياة. تعرف على الأشجار والحيوانات والحفاظ على البيئة.',
    unlocked: true,
    image: 'assets/images/forest.jpg',
    levels: [
      Level(
        title: 'أسئلة عن الغابة',
        unlocked: true,
        gameType: GameType.quiz,
        targetScore: 200,
        gameData: [  // يجب أن تكون قائمة List<Question>
          Question(
            question: 'أي شجرة تعرف باسم "ملكة الغابة"؟',
            options: ['البلوط', 'الصنوبر', 'القيقب', 'البتولا'],
            correctAnswerIndex: 0,
            explanation: 'شجرة البلوط تسمى غالباً "ملكة الغابة" بسبب قوتها وعمرها الطويل.',
          ),
          Question(
            question: 'ما هو الدور الرئيسي للأشجار في النظام البيئي؟',
            options: ['توفير الظل', 'إنتاج الأكسجين', 'الجمال الطبيعي', 'توفير الخشب'],
            correctAnswerIndex: 1,
            explanation: 'الأشجار تنتج الأكسجين عبر عملية البناء الضوئي، وهو أساسي لمعظم الكائنات الحية.',
          ),
          Question(
            question: 'أي حيوان يساعد في نشر بذور الغابة؟',
            options: ['السناجب', 'الدببة', 'الطيور', 'جميع ما سبق'],
            correctAnswerIndex: 3,
            explanation: 'العديد من حيوانات الغابة بما فيها السناجب والدببة والطيور تساعد في نشر البذور.',
          ),
        ],
      ),
      Level(
        title: 'تنظيف الحديقة',
        unlocked: true,
        gameType: GameType.cleanUp,
        targetScore: 300,
        gameData: CleanUpGame(
          instruction: 'اسحب النفايات إلى سلة المهملات لتنظيف الحديقة',
          background: 'park',
          trashItems: [
            TrashItem(id: '1', type: 'علبة', image: '🥫', correctBin: 'general'),
            TrashItem(id: '2', type: 'زجاجة', image: '🍶', correctBin: 'recycle'),
            TrashItem(id: '3', type: 'ورق', image: '📄', correctBin: 'recycle'),
            TrashItem(id: '4', type: 'قشرة موز', image: '🍌', correctBin: 'organic'),
            TrashItem(id: '5', type: 'كيس بلاستيك', image: '🛍️', correctBin: 'general'),
          ],
        ),
      ),
      Level(
        title: 'فرز النفايات',
        unlocked: false,
        gameType: GameType.sorting,
        targetScore: 350,
        gameData: SortingGame(
          instruction: 'فرز النفايات إلى الفئة الصحيحة',
          categories: ['🗑️ عام', '♻️ قابل لإعادة التدوير', '🍎 عضوي'],
          items: [
            WasteItem(id: '1', label: 'زجاجة بلاستيك', image: '🧴', correctCategory: '♻️ قابل لإعادة التدوير'),
            WasteItem(id: '2', label: 'قشرة برتقال', image: '🍊', correctCategory: '🍎 عضوي'),
            WasteItem(id: '3', label: 'علبة معدنية', image: '🥫', correctCategory: '♻️ قابل لإعادة التدوير'),
            WasteItem(id: '4', label: 'كيس رقائق', image: '🥔', correctCategory: '🗑️ عام'),
            WasteItem(id: '5', label: 'ورق مقوى', image: '📦', correctCategory: '♻️ قابل لإعادة التدوير'),
            WasteItem(id: '6', label: 'بقية طعام', image: '🍽️', correctCategory: '🍎 عضوي'),
          ],
        ),
      ),
    ],
  ),
  Biome(
    title: 'شاطئ البحر',
    emoji: '🏖️',
    description: 'حماية الشواطئ والبحار من التلوث البلاستيكي.',
    unlocked: true,
    image: 'assets/images/beach.jpg',
    levels: [
      Level(
        title: 'أسئلة البحر',
        unlocked: true,
        gameType: GameType.quiz,
        targetScore: 200,
        gameData: [
          Question(
            question: 'كم سنة تستغرق الزجاجة البلاستيكية لتتحلل في البحر؟',
            options: ['5 سنوات', '50 سنة', '100 سنة', '450 سنة'],
            correctAnswerIndex: 3,
            explanation: 'الزجاجات البلاستيكية تستغرق 450 سنة لتتحلل في البحر!',
          ),
          Question(
            question: 'ما هو تأثير البلاستيك على السلاحف البحرية؟',
            options: [
              'تأكله thinking it\'s food',
              'تتجنبه',
              'يساعدها على السباحة',
              'لا يؤثر عليها'
            ],
            correctAnswerIndex: 0,
            explanation: 'السلاحف تأكل الأكياس البلاستيكية thinking they\'re jellyfish.',
          ),
          Question(
            question: 'ما هو أفضل طريقة لحماية الشواطئ؟',
            options: [
              'رمي النفايات في البحر',
              'تنظيف الشاطئ بعد الزيارة',
              'إخفاء النفايات تحت الرمال',
              'ترك النفايات للعوامل الجوية'
            ],
            correctAnswerIndex: 1,
            explanation: 'تنظيف الشاطئ بعد الزيارة يحمي الكائنات البحرية ويحافظ على جمال الشاطئ.',
          ),
        ],
      ),
      Level(
        title: 'تنظيف الشاطئ',
        unlocked: true,
        gameType: GameType.cleanUp,
        targetScore: 400,
        gameData: CleanUpGame(
          instruction: 'نظف الشاطئ بإزالة جميع النفايات',
          background: 'beach',
          trashItems: [
            TrashItem(id: '1', type: 'زجاجة', image: '🍾', correctBin: 'recycle'),
            TrashItem(id: '2', type: 'كيس بلاستيك', image: '🛍️', correctBin: 'general'),
            TrashItem(id: '3', type: 'علبة', image: '🥫', correctBin: 'recycle'),
            TrashItem(id: '4', type: 'قنينة ماء', image: '💧', correctBin: 'recycle'),
            TrashItem(id: '5', type: 'شبكة صيد', image: '🎣', correctBin: 'general'),
            TrashItem(id: '6', type: 'غطاء بلاستيك', image: '🧴', correctBin: 'general'),
          ],
        ),
      ),
    ],
  ),
  Biome(
    title: 'إعادة التدوير',
    emoji: '♻️',
    description: 'تعلم فن إعادة التدوير وكيفية فرز المواد المختلفة.',
    unlocked: false,
    image: 'assets/images/recycling.jpg',
    levels: [
      Level(
        title: 'أسئلة إعادة التدوير',
        unlocked: false,
        gameType: GameType.quiz,
        targetScore: 250,
        gameData: [
          Question(
            question: 'أي من هذه المواد يمكن إعادة تدويرها؟',
            options: [
              'زجاج مكسور',
              'بلاستيك نظيف',
              'ورق ملوث بالطعام',
              'كل ما سبق'
            ],
            correctAnswerIndex: 1,
            explanation: 'البلاستيك النظيف فقط يمكن إعادة تدويره.',
          ),
          Question(
            question: 'ما فائدة إعادة التدوير؟',
            options: [
              'توفير الطاقة',
              'تقليل التلوث',
              'الحفاظ على الموارد',
              'جميع ما سبق'
            ],
            correctAnswerIndex: 3,
            explanation: 'إعادة التدوير تساعد في توفير الطاقة، تقليل التلوث، والحفاظ على الموارد الطبيعية.',
          ),
        ],
      ),
    ],
  ),
];