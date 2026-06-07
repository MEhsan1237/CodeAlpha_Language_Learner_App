// ── ARABIC ────────────────────────────────────────────────────────────
import '../../core/constants/app_constants.dart';

import '../models/language_models.dart';

final List<LessonModel> arabicLessons = [
  LessonModel(
    id: 'ar_voc_1',
    title: 'التحيات Greetings',
    description: 'Essential Arabic greetings and responses',
    category: CategoryType.vocabulary,
    languageCode: 'ar',
    difficulty: 1,
    xpReward: 50,
    duration: '9 min',
    words: [
      WordModel(id: 'ar_1', word: 'مرحبا (Marhaba)', translation: 'Hello / Welcome', pronunciation: 'MAR-ha-ba', exampleSentence: 'مرحبا! كيف حالك؟', exampleTranslation: 'Hello! How are you?', category: CategoryType.vocabulary, languageCode: 'ar'),
      WordModel(id: 'ar_2', word: 'السلام عليكم', translation: 'Peace be upon you (greeting)', pronunciation: 'As-salamu alaykum', exampleSentence: 'السلام عليكم، أهلاً وسهلاً!', exampleTranslation: 'Peace be upon you, welcome!', category: CategoryType.vocabulary, languageCode: 'ar'),
      WordModel(id: 'ar_3', word: 'وعليكم السلام', translation: 'And upon you peace (response)', pronunciation: 'Wa alaykum as-salam', exampleSentence: 'السلام عليكم. ـ وعليكم السلام.', exampleTranslation: 'Peace be upon you. - And upon you peace.', category: CategoryType.vocabulary, languageCode: 'ar'),
      WordModel(id: 'ar_4', word: 'شكراً (Shukran)', translation: 'Thank you', pronunciation: 'SHUK-ran', exampleSentence: 'شكراً جزيلاً على مساعدتك.', exampleTranslation: 'Thank you very much for your help.', category: CategoryType.vocabulary, languageCode: 'ar'),
      WordModel(id: 'ar_5', word: 'عفواً (Afwan)', translation: 'You\'re welcome / Excuse me', pronunciation: 'AF-wan', exampleSentence: 'شكراً. ـ عفواً، لا شكر على واجب.', exampleTranslation: 'Thank you. - You\'re welcome, don\'t mention it.', category: CategoryType.vocabulary, languageCode: 'ar'),
      WordModel(id: 'ar_6', word: 'من فضلك (Min fadlik)', translation: 'Please', pronunciation: 'MIN fad-lik', exampleSentence: 'كوب ماء من فضلك.', exampleTranslation: 'A glass of water, please.', category: CategoryType.vocabulary, languageCode: 'ar'),
      WordModel(id: 'ar_7', word: 'مع السلامة', translation: 'Goodbye', pronunciation: 'Ma\'a as-salama', exampleSentence: 'مع السلامة! إلى اللقاء!', exampleTranslation: 'Goodbye! Until we meet again!', category: CategoryType.vocabulary, languageCode: 'ar'),
      WordModel(id: 'ar_8', word: 'أهلاً وسهلاً', translation: 'Welcome / Nice to meet you', pronunciation: 'AH-lan wa-SAH-lan', exampleSentence: 'أهلاً وسهلاً في بلدنا!', exampleTranslation: 'Welcome to our country!', category: CategoryType.vocabulary, languageCode: 'ar'),
    ],
  ),
  LessonModel(
    id: 'ar_voc_2',
    title: 'الأرقام Numbers',
    description: 'Count in Arabic from 1 to 10',
    category: CategoryType.vocabulary,
    languageCode: 'ar',
    difficulty: 1,
    xpReward: 55,
    duration: '10 min',
    words: [
      WordModel(id: 'ar_n1', word: 'واحد (Wāhid)', translation: 'One', pronunciation: 'WA-hid', exampleSentence: 'عندي ولد واحد.', exampleTranslation: 'I have one son.', category: CategoryType.vocabulary, languageCode: 'ar'),
      WordModel(id: 'ar_n2', word: 'اثنان (Ithnān)', translation: 'Two', pronunciation: 'ITH-nan', exampleSentence: 'اشتريت اثنين من الكتب.', exampleTranslation: 'I bought two books.', category: CategoryType.vocabulary, languageCode: 'ar'),
      WordModel(id: 'ar_n3', word: 'ثلاثة (Thalātha)', translation: 'Three', pronunciation: 'tha-LA-tha', exampleSentence: 'لديّ ثلاثة أصدقاء مقربين.', exampleTranslation: 'I have three close friends.', category: CategoryType.vocabulary, languageCode: 'ar'),
      WordModel(id: 'ar_n4', word: 'خمسة (Khamsa)', translation: 'Five', pronunciation: 'KHAM-sa', exampleSentence: 'الصلاة خمس مرات في اليوم.', exampleTranslation: 'Prayer is five times a day.', category: CategoryType.vocabulary, languageCode: 'ar'),
      WordModel(id: 'ar_n5', word: 'عشرة (Ashara)', translation: 'Ten', pronunciation: 'ASH-a-ra', exampleSentence: 'عندي عشرة دقائق فقط.', exampleTranslation: 'I only have ten minutes.', category: CategoryType.vocabulary, languageCode: 'ar'),
      WordModel(id: 'ar_n6', word: 'كم الساعة؟', translation: 'What time is it?', pronunciation: 'Kam as-sa\'a?', exampleSentence: 'عفواً، كم الساعة الآن؟', exampleTranslation: 'Excuse me, what time is it now?', category: CategoryType.vocabulary, languageCode: 'ar'),
      WordModel(id: 'ar_n7', word: 'اليوم', translation: 'Today', pronunciation: 'Al-yawm', exampleSentence: 'اليوم الطقس جميل جداً.', exampleTranslation: 'Today the weather is very beautiful.', category: CategoryType.vocabulary, languageCode: 'ar'),
      WordModel(id: 'ar_n8', word: 'غداً (Ghadan)', translation: 'Tomorrow', pronunciation: 'GHA-dan', exampleSentence: 'غداً سنسافر إلى القاهرة.', exampleTranslation: 'Tomorrow we will travel to Cairo.', category: CategoryType.vocabulary, languageCode: 'ar'),
    ],
  ),
  LessonModel(
    id: 'ar_phr_1',
    title: 'عبارات يومية Daily Phrases',
    description: 'Practical phrases for everyday Arabic',
    category: CategoryType.phrases,
    languageCode: 'ar',
    difficulty: 2,
    xpReward: 65,
    duration: '11 min',
    words: [
      WordModel(id: 'ar_p1', word: 'لا أفهم (Lā afham)', translation: 'I don\'t understand', pronunciation: 'La AF-ham', exampleSentence: 'آسف، لا أفهم. هل يمكنك التكرار؟', exampleTranslation: 'Sorry, I don\'t understand. Can you repeat?', category: CategoryType.phrases, languageCode: 'ar'),
      WordModel(id: 'ar_p2', word: 'هل تتكلم الإنجليزية؟', translation: 'Do you speak English?', pronunciation: 'Hal tatakallem al-ingliziyya?', exampleSentence: 'عفواً، هل تتكلم الإنجليزية؟', exampleTranslation: 'Excuse me, do you speak English?', category: CategoryType.phrases, languageCode: 'ar'),
      WordModel(id: 'ar_p3', word: 'أين...؟ (Ayna)', translation: 'Where is...?', pronunciation: 'AY-na?', exampleSentence: 'أين المحطة من فضلك؟', exampleTranslation: 'Where is the station, please?', category: CategoryType.phrases, languageCode: 'ar'),
      WordModel(id: 'ar_p4', word: 'بكم هذا؟', translation: 'How much is this?', pronunciation: 'Bi-kam hādha?', exampleSentence: 'بكم هذا الكتاب؟', exampleTranslation: 'How much is this book?', category: CategoryType.phrases, languageCode: 'ar'),
      WordModel(id: 'ar_p5', word: 'أريد... (Urīd)', translation: 'I want...', pronunciation: 'U-REED', exampleSentence: 'أريد طلب الطعام.', exampleTranslation: 'I want to order food.', category: CategoryType.phrases, languageCode: 'ar'),
      WordModel(id: 'ar_p6', word: 'مكتبة / مستشفى', translation: 'Bookstore / Hospital', pronunciation: 'MAK-ta-ba / Mus-tash-fa', exampleSentence: 'أحتاج الذهاب إلى المستشفى.', exampleTranslation: 'I need to go to the hospital.', category: CategoryType.phrases, languageCode: 'ar'),
      WordModel(id: 'ar_p7', word: 'بالتوفيق!', translation: 'Good luck!', pronunciation: 'Bil-tawfeeq!', exampleSentence: 'بالتوفيق في الامتحان!', exampleTranslation: 'Good luck on the exam!', category: CategoryType.phrases, languageCode: 'ar'),
      WordModel(id: 'ar_p8', word: 'إن شاء الله', translation: 'God willing / Hopefully', pronunciation: 'In sha\' Allah', exampleSentence: 'سأزورك غداً إن شاء الله.', exampleTranslation: 'I will visit you tomorrow, God willing.', category: CategoryType.phrases, languageCode: 'ar'),
    ],
  ),
];