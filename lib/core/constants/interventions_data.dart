import '../models/app_models.dart';

/// Structured entry in the Problems & Interventions table (FR 2.3–2.6).
class InterventionOption {
  const InterventionOption({
    required this.id,
    required this.problemId,
    required this.titleEn,
    required this.titleAr,
    required this.explanationEn,
    required this.explanationAr,
    required this.actionHintEn,
    required this.actionHintAr,
    required this.durationMinutes,
  });

  final String id;
  final String problemId;
  final String titleEn;
  final String titleAr;
  final String explanationEn;
  final String explanationAr;
  final String actionHintEn;
  final String actionHintAr;
  final int durationMinutes;
}

class ProblemEntry {
  const ProblemEntry({
    required this.id,
    required this.labelEn,
    required this.labelAr,
    required this.keywords,
    required this.interventions,
  });

  final String id;
  final String labelEn;
  final String labelAr;
  final List<String> keywords;
  final List<InterventionOption> interventions;
}

/// Problems & Interventions catalog derived directly from the FocusShift SRS
/// and the Buddy specification provided by the user.
class InterventionsCatalog {
  InterventionsCatalog._();

  static const List<ProblemEntry> problems = [
    ProblemEntry(
      id: 'start',
      labelEn: "Not knowing where to start",
      labelAr: 'مش عارف أبدأ منين',
      keywords: [
        'start', 'begin', 'stuck', 'blank', 'where', 'open', 'how',
        'ابدأ', 'أبدأ', 'البداية', 'مش عارف', 'منين', 'تايه', 'عالق',
      ],
      interventions: [
        InterventionOption(
          id: 'tiny_first_step',
          problemId: 'start',
          titleEn: 'One tiny first step',
          titleAr: 'خطوة أولى صغيرة جداً',
          explanationEn:
              'Helps when starting feels unclear by shrinking the first move to 2 minutes.',
          explanationAr:
              'بتساعد لما البداية تكون مش واضحة عن طريق تصغير أول حركة لدقيقتين بس.',
          actionHintEn: 'Open your notes and read just the first heading.',
          actionHintAr: 'افتح المذكرة واقرأ أول عنوان فقط.',
          durationMinutes: 2,
        ),
        InterventionOption(
          id: 'two_min_rule',
          problemId: 'start',
          titleEn: '2-minute gentle start',
          titleAr: 'بداية هادية دقيقتين',
          explanationEn:
              'Lowers the barrier to starting — you can stop after 2 minutes if you want.',
          explanationAr:
              'بتقلل رهبة البداية — وتقدر توقف بعد دقيقتين لو حبيت.',
          actionHintEn: 'Set a 2-minute timer and just skim one paragraph.',
          actionHintAr: 'اضبط تايمر دقيقتين وبص بصّة سريعة على فقرة واحدة.',
          durationMinutes: 2,
        ),
      ],
    ),
    ProblemEntry(
      id: 'too_big',
      labelEn: 'Task feels too big',
      labelAr: 'المهمة كبيرة أوي',
      keywords: [
        'big', 'huge', 'overwhelm', 'long', 'much', 'heavy', 'split', 'break',
        'كبير', 'كبيرة', 'كتير', 'ضخم', 'تتقسم', 'ثقيل', 'تقيل', 'تراكم',
      ],
      interventions: [
        InterventionOption(
          id: 'split_3_5_steps',
          problemId: 'too_big',
          titleEn: 'Split into 3–5 steps with time estimates',
          titleAr: 'تقسيم المهمة لـ 3–5 خطوات بوقت لكل خطوة',
          explanationEn:
              'Makes an overwhelming task manageable by turning it into small timed pieces.',
          explanationAr:
              'بتخلي المهمة الكبيرة أسهل لما تتحول لخطوات صغيرة محددة بوقت.',
          actionHintEn: 'Write 3–5 steps (10–15 min each) and pick only the first one.',
          actionHintAr: 'اكتب 3–5 خطوات (10–15 دقيقة للواحدة) وابدأ بالأولى فقط.',
          durationMinutes: 15,
        ),
        InterventionOption(
          id: 'interim_deadlines',
          problemId: 'too_big',
          titleEn: 'Add short interim checkpoints',
          titleAr: 'مواعيد مرحلية قصيرة',
          explanationEn:
              'Spreads a long task across small checkpoints instead of one scary deadline.',
          explanationAr:
              'بتوزع المهمة الطويلة على نقاط قريبة بدل ما تكون ميعاد تسليم واحد مخيف.',
          actionHintEn: 'Add 2–3 mini checkpoints before the final due date.',
          actionHintAr: 'حط نقطتين أو 3 للمراجعة قبل الميعاد النهائي.',
          durationMinutes: 10,
        ),
      ],
    ),
    ProblemEntry(
      id: 'worry',
      labelEn: 'Worry or difficult feelings',
      labelAr: 'قلق أو مشاعر صعبة',
      keywords: [
        'worry', 'worried', 'anxious', 'stress', 'afraid', 'fear', 'nervous', 'fail', 'overwhelmed', 'sad',
        'قلق', 'قلقان', 'خايف', 'متوتر', 'توتر', 'ضغط', 'زعلان', 'مشاعر', 'خوف',
      ],
      interventions: [
        InterventionOption(
          id: 'breathing_4_6',
          problemId: 'worry',
          titleEn: 'Short breathing exercise (4–6)',
          titleAr: 'تمرين تنفس قصير (4–6)',
          explanationEn:
              'Calms physical tension before studying so it is easier to think clearly.',
          explanationAr:
              'بيهدّي التوتر الجسدي قبل المذاكرة عشان تقدر تفكر براحة.',
          actionHintEn: 'Inhale slowly for 4 seconds, exhale for 6 seconds, 3 times.',
          actionHintAr: 'خد نفس 4 ثواني، وطلّعه ببطء في 6 ثواني، كرر 3 مرات.',
          durationMinutes: 2,
        ),
        InterventionOption(
          id: 'acceptance_exercise',
          problemId: 'worry',
          titleEn: 'Short acceptance exercise',
          titleAr: 'تمرين تقبّل قصير',
          explanationEn:
              'Helps you sit gently with difficult feelings without fighting yourself.',
          explanationAr:
              'بيساعدك تتقبل الشعور الصعب بلطف من غير ما تلوم نفسك.',
          actionHintEn: 'Name the feeling, remind yourself it is temporary, then take one calm step.',
          actionHintAr: 'سمّي الشعور، فكّر نفسك إنه مؤقت، وخد خطوة واحدة هادية.',
          durationMinutes: 3,
        ),
      ],
    ),
    ProblemEntry(
      id: 'perfectionism',
      labelEn: 'Perfectionism',
      labelAr: 'الكمالية الزائدة',
      keywords: [
        'perfect', 'perfection', 'good enough', 'mistake', 'wrong', 'redo', 'not good',
        'مثالي', 'مثالية', 'كفاية', 'غلط', 'غلطت', 'أعيد', 'مش كويس', 'كمالية',
      ],
      interventions: [
        InterventionOption(
          id: 'good_enough_limit',
          problemId: 'perfectionism',
          titleEn: 'Define "good enough" + time limit',
          titleAr: 'تحديد مستوى "كفاية وحلو" + حد أقصى للوقت',
          explanationEn:
              'Stops endless polishing by deciding ahead of time what counts as finished.',
          explanationAr:
              'بتوقف المراجعة اللانهائية لما تحدد من الأول إيه اللي يعتبر "تمام".',
          actionHintEn: 'Write one sentence for "good enough" and cap the task at 25–40 min.',
          actionHintAr: 'اكتب جملة واحدة لمستوى "كفاية" وحط حد أقصى 25–40 دقيقة.',
          durationMinutes: 25,
        ),
        InterventionOption(
          id: 'mistakes_log',
          problemId: 'perfectionism',
          titleEn: 'Log a small mistake kindly',
          titleAr: 'تسجيل خطأ صغير بلطف',
          explanationEn:
              'Treats small mistakes as normal learning steps instead of failures.',
          explanationAr:
              'بيتعامل مع الغلط الصغير كجزء طبيعي من التعلم مش فشل.',
          actionHintEn: 'Write one small mistake you noticed and one kind takeaway.',
          actionHintAr: 'اكتب غلط صغير لاحظته وحاجة بسيطة اتعلمتها منه.',
          durationMinutes: 3,
        ),
      ],
    ),
    ProblemEntry(
      id: 'distraction',
      labelEn: 'Phone distraction',
      labelAr: 'تشتّت الموبايل',
      keywords: [
        'phone', 'distract', 'scroll', 'social', 'tiktok', 'instagram', 'youtube', 'notification', 'focus',
        'موبايل', 'تليفون', 'تشتت', 'تشتّت', 'سوشيال', 'انستجرام', 'تيكتوك', 'يوتيوب', 'إشعارات', 'تركيز',
      ],
      interventions: [
        InterventionOption(
          id: 'if_then_plan',
          problemId: 'distraction',
          titleEn: '"If ... then I will ..." distraction plan',
          titleAr: 'خطة "لو اتشتتّ… هعمل…"',
          explanationEn:
              'Gives your brain an automatic backup action the moment a distraction shows up.',
          explanationAr:
              'بتدي مخك رد فعل جاهز وسريع أول ما يظهر أي مشتت.',
          actionHintEn: 'Example: If I reach for my phone, I will put it out of reach and read 1 line.',
          actionHintAr: 'مثال: لو مسكت الموبايل، هحطه بعيد وأقرأ سطر واحد.',
          durationMinutes: 2,
        ),
        InterventionOption(
          id: 'app_block_setup',
          problemId: 'distraction',
          titleEn: 'Focus session with app blocking & muted alerts',
          titleAr: 'جلسة تركيز مع حظر التطبيقات وكتم الإشعارات',
          explanationEn:
              'Removes tempting apps and pauses alerts during your work block.',
          explanationAr:
              'بتقلل المغريات وتوقف الإشعارات مؤقتاً أثناء جلسة التركيز.',
          actionHintEn: 'Enable Distraction Control for your next 25-minute focus block.',
          actionHintAr: 'شغّل التحكم في التشتت في جلسة التركيز الجاية.',
          durationMinutes: 25,
        ),
      ],
    ),
    ProblemEntry(
      id: 'low_energy',
      labelEn: 'Boredom or low energy',
      labelAr: 'ملل أو طاقة قليلة',
      keywords: [
        'tired', 'bored', 'sleepy', 'energy', 'lazy', 'exhausted', 'drain',
        'تعبان', 'زهقان', 'ملل', 'نعسان', 'طاقة', 'مكسل', 'مرهق', 'فاصل',
      ],
      interventions: [
        InterventionOption(
          id: 'movement_break',
          problemId: 'low_energy',
          titleEn: 'Light movement & water reset',
          titleAr: 'حركة خفيفة وشرب مياه',
          explanationEn:
              'Gives a gentle physical refresh before doing a lighter first step.',
          explanationAr:
              'بتنشط جسمك بلطف قبل ما تبدأ خطوة خفيفة.',
          actionHintEn: 'Stand up, stretch for 1 minute, drink water, then do 10 focused minutes.',
          actionHintAr: 'قف واتمدد دقيقة، اشرب مياه، وبعدين اشتغل 10 دقايق بس.',
          durationMinutes: 10,
        ),
        InterventionOption(
          id: 'short_focus_block',
          problemId: 'low_energy',
          titleEn: 'Shorter 10-minute focus session',
          titleAr: 'جلسة تركيز قصيرة 10 دقايق',
          explanationEn:
              'Matches your current energy instead of forcing a long 25–45 minute block.',
          explanationAr:
              'بتناسب طاقتك دلوقتي بدل ما تضغط على نفسك بجلسة طويلة.',
          actionHintEn: 'Work for 10 minutes on the easiest step, then take a 3-minute break.',
          actionHintAr: 'اشتغل 10 دقايق على أسهل خطوة وخد راحة 3 دقايق.',
          durationMinutes: 10,
        ),
      ],
    ),
  ];

  static ProblemEntry? findProblem(String id) {
    for (final p in problems) {
      if (p.id == id) return p;
    }
    return null;
  }

  static List<InterventionOption> get allInterventions =>
      problems.expand((p) => p.interventions).toList();
}

/// FR 1.3, FR 1.5, FR 1.6: Exactly 8 optional, non-medical onboarding questions.
class OnboardingQuestion {
  const OnboardingQuestion({
    required this.id,
    required this.questionEn,
    required this.questionAr,
    required this.options,
  });

  final String id;
  final String questionEn;
  final String questionAr;
  final List<(String key, String en, String ar)> options;
}

const List<OnboardingQuestion> kOnboardingQuestions = [
  OnboardingQuestion(
    id: 'q1_start',
    questionEn: 'How often do you struggle to know where to start a study task?',
    questionAr: 'كام مرة بتحس إنك مش عارف تبدأ مذاكرة منين؟',
    options: [
      ('rarely', 'Rarely', 'نادراً'),
      ('sometimes', 'Sometimes', 'أحياناً'),
      ('often', 'Often', 'كتير'),
    ],
  ),
  OnboardingQuestion(
    id: 'q2_size',
    questionEn: 'How often does a task feel too big to tackle right now?',
    questionAr: 'كام مرة بتحس إن المهمة كبيرة أوي وصعبة؟',
    options: [
      ('rarely', 'Rarely', 'نادراً'),
      ('sometimes', 'Sometimes', 'أحياناً'),
      ('often', 'Often', 'كتير'),
    ],
  ),
  OnboardingQuestion(
    id: 'q3_worry',
    questionEn: 'How often does worry or pressure make you postpone studying?',
    questionAr: 'كام مرة القلق أو الضغط بيخليك تأجل المذاكرة؟',
    options: [
      ('rarely', 'Rarely', 'نادراً'),
      ('sometimes', 'Sometimes', 'أحياناً'),
      ('often', 'Often', 'كتير'),
    ],
  ),
  OnboardingQuestion(
    id: 'q4_perfect',
    questionEn: 'How often do you delay starting because you want it to be perfect?',
    questionAr: 'كام مرة بتتأخر في البداية عشان عايز الحاجة تطلع مثالية؟',
    options: [
      ('rarely', 'Rarely', 'نادراً'),
      ('sometimes', 'Sometimes', 'أحياناً'),
      ('often', 'Often', 'كتير'),
    ],
  ),
  OnboardingQuestion(
    id: 'q5_phone',
    questionEn: 'How often does your phone pull you away while studying?',
    questionAr: 'كام مرة الموبايل بيشتّتك وإنت بتذاكر؟',
    options: [
      ('rarely', 'Rarely', 'نادراً'),
      ('sometimes', 'Sometimes', 'أحياناً'),
      ('often', 'Often', 'كتير'),
    ],
  ),
  OnboardingQuestion(
    id: 'q6_energy',
    questionEn: 'How often do you feel low on energy or bored when starting?',
    questionAr: 'كام مرة بتحس بملل أو طاقة قليلة لما تيجي تبدأ؟',
    options: [
      ('rarely', 'Rarely', 'نادراً'),
      ('sometimes', 'Sometimes', 'أحياناً'),
      ('often', 'Often', 'كتير'),
    ],
  ),
  OnboardingQuestion(
    id: 'q7_best_time',
    questionEn: 'When do you usually prefer to study?',
    questionAr: 'إمتى بتفضّل تذاكر عادةً؟',
    options: [
      ('morning', 'Morning', 'الصبح'),
      ('afternoon', 'Afternoon', 'الضهر / العصر'),
      ('evening', 'Evening', 'بالليل'),
    ],
  ),
  OnboardingQuestion(
    id: 'q8_style',
    questionEn: 'How would you like Buddy to talk to you?',
    questionAr: 'تحب "بادي" يكلمك بأي أسلوب؟',
    options: [
      ('directSteps', 'Direct steps', 'خطوات مباشرة'),
      ('quickQuestions', 'Quick questions', 'أسئلة سريعة'),
      ('openConversation', 'Open conversation', 'كلام مفتوح'),
    ],
  ),
];

/// FR 8.3: Light physical movement break suggestions.
const List<(String en, String ar)> kMovementBreaks = [
  ('Stand up and roll your shoulders 10 times.', 'قف ولفّ كتافك 10 مرات بلطف.'),
  ('Drink a glass of water and look out a window for 20 seconds.', 'اشرب كوباية مياه وبص من الشباك 20 ثانية.'),
  ('Stretch your arms above your head for 30 seconds.', 'مدّ دراعاتك لفوق 30 ثانية.'),
  ('Walk around the room for 2 minutes.', 'اتمشى في الأوضة دقيقتين.'),
  ('Rest your eyes away from screens for 20 seconds.', 'ريّح عينك بعيد عن الشاشة 20 ثانية.'),
];

/// FR 3.4: Gentle alternative activities after postponing a task.
const List<(String en, String ar)> kAlternativeActivities = [
  ('Take a 5-minute walk or drink water', 'اتمشى 5 دقايق أو اشرب مياه'),
  ('Switch to a smaller 5-minute step', 'حوّل لخطوة أصغر مدتها 5 دقايق'),
  ('Tidy one corner of your desk', 'رتّب ركن صغير في مكتبك'),
  ('Try a 2-minute breathing reset', 'جرّب تمرين تنفس دقيقتين'),
  ('Work on an easier task first', 'ابدأ بمهمة أسهل الأول'),
];

/// Default editable task templates (FR 6.6).
List<TaskTemplate> defaultTaskTemplates() => [
      TaskTemplate(
        id: 'tpl_chapter',
        name: 'Study a chapter',
        course: 'Personal',
        steps: [
          TaskStep(title: 'Skim headings & summary', estimatedMinutes: 10),
          TaskStep(title: 'Read key sections', estimatedMinutes: 20),
          TaskStep(title: 'Write 5 short bullet notes', estimatedMinutes: 15),
          TaskStep(title: 'Solve 3 quick practice questions', estimatedMinutes: 15),
        ],
      ),
      TaskTemplate(
        id: 'tpl_assignment',
        name: 'Complete an assignment',
        course: 'Personal',
        steps: [
          TaskStep(title: 'Read instructions & rubric', estimatedMinutes: 5),
          TaskStep(title: 'Draft rough answers/outline', estimatedMinutes: 25),
          TaskStep(title: 'Check against "good enough"', estimatedMinutes: 10),
          TaskStep(title: 'Submit cleanly', estimatedMinutes: 5),
        ],
      ),
      TaskTemplate(
        id: 'tpl_exam_prep',
        name: 'Exam revision block',
        course: 'Personal',
        steps: [
          TaskStep(title: 'Pick 1 weak topic', estimatedMinutes: 5),
          TaskStep(title: 'Review examples', estimatedMinutes: 20),
          TaskStep(title: 'Quiz yourself without notes', estimatedMinutes: 15),
        ],
      ),
    ];

/// Default small rewards (FR 10.2).
List<RewardItem> defaultRewards() => [
      RewardItem(id: 'rwd_tea', title: 'Make a warm cup of tea or coffee', costPoints: 10),
      RewardItem(id: 'rwd_song', title: 'Listen to 1 favorite song', costPoints: 10),
      RewardItem(id: 'rwd_stretch', title: '5-minute relaxing break', costPoints: 15),
      RewardItem(id: 'rwd_episode', title: 'Watch a short video after finishing', costPoints: 30),
    ];

/// Small starter feeling chips (FR 3.1).
const List<(String key, String en, String ar)> kFeelingOptions = [
  ('calm', 'Calm', 'هادي'),
  ('motivated', 'Ready', 'مستعد'),
  ('unsure', 'Unsure', 'مش متأكد'),
  ('stressed', 'Stressed', 'متوتر'),
  ('overwhelmed', 'Overwhelmed', 'مضغوط'),
  ('tired', 'Tired', 'تعبان'),
  ('bored', 'Bored', 'زهقان'),
];

/// Keywords for FR 3.9 severe distress detection.
const List<String> kSevereDistressKeywords = [
  'kill myself',
  'suicide',
  'end my life',
  'want to die',
  'hurt myself',
  'self harm',
  'self-harm',
  'can\'t go on',
  'hopeless',
  'أنتحر',
  'انتحار',
  'أقتل نفسي',
  'عايز أموت',
  'عايزة أموت',
  'أؤذي نفسي',
  'مش قادر أكمل حياتي',
  'مش قادرة أكمل حياتي',
];
