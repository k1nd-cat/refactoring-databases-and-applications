// import 'dart:math';
//
// import 'chat_preview.dart';
//
// List<Folder> foldersExample = [
//   Folder(id: 1, name: 'Family'),
//   Folder(id: 3, name: 'Job'),
//   Folder(id: 4, name: 'Friends'),
//   Folder(id: 7, name: 'Management'),
//   Folder(id: 11, name: 'Personal'),
//   Folder(id: 12, name: 'Staff'),
//   Folder(id: 13, name: 'Tourism'),
// ];
//
// List<String> messageExample = [
//   "Have you ever tried sleeping in water?",
//   "Chocolate milk comes from brown cows, you know.",
//   "Never play golf with a doctor who wears green socks.",
//   "Did you hear about the guy who lost his left side? He's all right now.",
//   "Why don't skeletons fight each other? They don't have the guts.",
//   "What do you call fake spaghetti? An impasta!",
//   "I'm reading a book on anti-gravity. It's impossible to put down!",
//   "I used to be a baker, but I couldn't make enough dough.",
//   "Why did the scarecrow get promoted? Because he was outstanding in his field.",
//   "Time flies like an arrow; fruit flies like a banana.",
//   "I'm on a seafood diet. I see food, and I eat it.",
//   "Why don't oysters donate to charity? Because they're shellfish.",
//   "I told my wife she was drawing her eyebrows too high. She looked surprised.",
//   "What do you call cheese that isn't yours? Nacho cheese.",
//   "I'd tell you a joke about paper, but it's not worth it.",
//   "Why don't scientists trust atoms? Because they make up everything!",
//   "I'm friends with the sun; we’re both ray-givers.",
//   "Just spent all day rearranging my house alphabetically... It was a real page-turner.",
//   "If April showers bring May flowers, what do May flowers bring? Pilgrims.",
//   "Why don't graveyards ever get overcrowded? People dying to get in.",
//   "I'm not a fan of seafood. I prefer it when fish keep to themselves.",
//   "What's orange and sounds like a parrot? A carrot.",
//   "I started a band called 'Anti-Social Media'. We'll friend you, but we won’t follow you back.",
//   "Why don't pirates take baths before they walk the plank? They'll just wash up on shore later.",
//   "I’m reading a book about teleportation. I might be done by the time you finish this sentence.",
//   "Ever tried to whistle underwater? It’s pretty hard to blow your own trumpet there.",
//   "Why don't eggs tell jokes? They'd crack each other up.",
//   "I wanted to make a belt out of watches, but then I realized it would be a waist of time.",
//   "What do you call a bear with no teeth? A gummy bear.",
//   "I'm so good at sleeping, I can do it with my eyes closed.",
//   "Why don't skeletons fight each other? They don't have the guts.",
//   "I'm on a rollercoaster of emotions, but mostly downhill.",
//   "They say money can't buy happiness, but it can buy WiFi, which is basically the same thing.",
//   "Why don't scientists trust atoms anymore? Because they make up everything!",
//   "I'm telling you this between friends, but actually, I'm telling everyone.",
//   "If you steal someone’s Wi-Fi, does that mean you're hacking or just borrowing?",
//   "I’d tell you a joke about construction workers, but I’m still working on it.",
//   "Why don't ghosts have friends? Because they have no body to hang out with.",
//   "I'm not arguing, I'm just explaining why I'm right.",
//   "Why don't skeletons use Git? Because they can't commit.",
//   "I'm not lazy, I'm just conserving energy for something important.",
//   "What do you call a fish wearing a bowtie? Sofishticated.",
//   "I'm not short, I'm fun-sized.",
//   "Why don't scientists trust atoms? Because they make up everything!",
//   "I'm not arguing, I'm just explaining why I'm correct.",
//   "Life is like a camera; focus on the good times, develop from the negatives, and keep shooting.",
//   "Why don't programmers ever get into arguments? Because they always flag their comments.",
//   "I'm not addicted to coffee, I can quit anytime... except Mondays through Fridays.",
//   "What do you call fake spaghetti? An impasta!",
//   "I'm not a big deal, but I am a little package full of joy.",
//   "Why don't skeletons start businesses? They lack the capital.",
//   "I'm not crazy, my brain just has better ideas than me.",
//   "What do you call a boomerang that doesn’t come back? A stick.",
//   "I'm not loud, I'm just passionate about everything.",
//   "Why don't scientists trust atoms? Because they make up everything!",
//   "I'm not bad at spelling, I'm just good at punctuation.",
//   "What do you call a duck that tells jokes? A quack-up!",
//   "I'm not late, I'm fashionably on time.",
//   "Why don't scientists trust atoms? Because they make up everything!",
//   "I'm not ignoring you, I'm just selectively hearing only compliments.",
//   "What do you call a bear with no teeth? A gummy bear.",
//   "I'm not weird, I'm limited edition.",
//   "Why don't skeletons work at night? They don't have the guts.",
//   "I'm not a morning person, I'm more of a noonish kind of individual.",
//   "Why don't scientists trust atoms? Because they make up everything!",
//   "I'm not clumsy, I'm just gravity testing.",
//   "What do you call a fish wearing a bowtie? Sofishticated.",
//   "I'm not lazy, I'm just resting my eyes."
// ];
//
// List<String> chatNamesExample = [
//   "Кодеры без сна", // Для программистов
//   "Coffee & Code", // Для тех, кто любит писать код за чашечкой кофе
//   "Ночные совы", // Для тех, кто работает ночью
//   "Morning Boosters", // Для утренних обсуждений
//   "StackOverflow Warriors", // Для разработчиков
//   "Pixel Perfect", // Для дизайнеров
//   "Data Wizards", // Для аналитиков данных
//   "AI Enthusiasts", // Для любителей искусственного интеллекта
//   "Crypto Kings", // Для криптоэнтузиастов
//   "DevOps Dynasty", // Для DevOps-инженеров
//   "Game Developers Guild", // Для разработчиков игр
//   "Mobile Magicians", // Для мобильных разработчиков
//   "Cloud Ninjas", // Для специалистов по облачным технологиям
//   "Security Shield", // Для специалистов по кибербезопасности
//   "UX/UI Dream Team", // Для команд дизайнеров
//   "Blockchain Builders", // Для создателей блокчейнов
//   "Startup Sprinters", // Для стартаперов
//   "Digital Nomads", // Для цифровых номадов
//   "Content Creators Club", // Для контент-мейкеров
//   "Marketing Mavericks", // Для маркетологов
//   "SEO Sorcerers", // Для специалистов по SEO
//   "Social Media Squad", // Для социальных медиа менеджеров
//   "E-commerce Experts", // Для экспертов электронной коммерции
//   "Growth Hackers", // Для ростовых хакеров
//   "Product Pioneers", // Для продуктовых менеджеров
//   "Sales Sharks", // Для продажников
//   "Customer Champions", // Для службы поддержки клиентов
//   "Business Brainstormers", // Для бизнес-стратегов
//   "Finance Forecasters", // Для финансистов
//   "Legal Lions", // Для юристов
//   "HR Heroes", // Для HR-специалистов
//   "Project Pilots", // Для менеджеров проектов
//   "Agile Avengers", // Для команд, работающих по Agile
//   "Scrum Masters", // Для мастеров Scrum
//   "Lean Leaders", // Для сторонников Lean-подхода
//   "Kanban Knights", // Для пользователей Kanban
//   "Remote Workers Paradise", // Для удалёнщиков
//   "Office Olympians", // Для офисных работников
//   "Learning Loopers", // Для любителей обучения
//   "Bookworms Club", // Для книжных червей
//   "Movie Marathoners", // Для любителей фильмов
//   "Music Makers", // Для музыкантов
//   "Artists Alliance", // Для художников
//   "Photography Passion", // Для фотографов
//   "Fitness Fanatics", // Для фанатов фитнеса
//   "Healthy Habits Hub", // Для приверженцев здорового образа жизни
//   "Travel Trailblazers", // Для путешественников
//   "Foodies Forever", // Для гурманов
//   "Culinary Creatives", // Для кулинаров
//   "Garden Growers", // Для садоводов
//   "Pet Lovers Paradise", // Для любителей животных
//   "Nature Navigators", // Для любителей природы
//   "Adventure Aces", // Для любителей приключений
//   "Sports Stars", // Для спортсменов
//   "Chess Champions", // Для шахматистов
//   "Puzzle Pros", // Для любителей головоломок
//   "Board Game Buffs", // Для игроков в настольные игры
//   "Card Game Connoisseurs", // Для картёжников
//   "Video Game Vanguards", // Для геймеров
//   "Esports Elite", // Для киберспортсменов
//   "Streamers Syndicate", // Для стримеров
//   "Cosplay Crew", // Для косплееров
//   "Comic Book Collectors", // Для коллекционеров комиксов
//   "Anime Admirers", // Для любителей аниме
//   "Manga Maniacs", // Для манга-фанатов
//   "Sci-Fi Seekers", // Для поклонников научной фантастики
//   "Fantasy Fans", // Для любителей фэнтези
//   "Horror Hounds", // Для любителей ужасов
//   "Thriller Thrivers", // Для поклонников триллеров
//   "Romance Readers", // Для романтиков
//   "Comedy Central", // Для любителей комедии
//   "Drama Divas", // Для драматургов
//   "History Hunters", // Для историков
//   "Science Scholars", // Для учёных
//   "Tech Titans", // Для технических специалистов
//   "Innovation Insiders", // Для инноваторов
//   "Future Forecasters", // Для футурологов
//   "Space Explorers", // Для астронавтов и космонавтов
//   "Robotics Revolutionaries", // Для робототехников
//   "3D Printing Pioneers", // Для пользователей 3D-печати
//   "Virtual Reality Visionaries", // Для создателей виртуальной реальности
//   "Augmented Reality Artists", // Для создателей дополненной реальности
//   "IoT Innovators", // Для специалистов по Интернету вещей
//   "Quantum Questers", // Для исследователей квантовых технологий
//   "Nanotech Nerds", // Для нанотехнологов
//   "Renewable Energy Rebels", // Для специалистов по возобновляемой энергии
//   "Green Guardians", // Для экологов
//   "Climate Crusaders", // Для борцов за климат
//   "Sustainability Soldiers", // Для приверженцев устойчивого развития
// ];
//
// List<String> users = [
//   'Alice',
//   'Bob',
//   'Charlie',
//   'Diana',
//   'Eve',
//   'Frank',
//   'Grace',
//   'Hank',
//   'Ivy',
//   'Jack'
// ];
//
// List<ChatPreview> getChatsExample() {
//   Random random = Random();
//   return List.generate(chatNamesExample.length, (index) {
//     List<ChatType> chatTypes = ChatType.values.toList();
//     final foldersCount = random.nextInt(5);
//     List<int> foldersIndex = generateRandomUniqueNumbers(foldersCount, foldersExample.length - 1);
//     List<Folder> folders = List.generate(foldersCount, (index) => foldersExample[foldersIndex[index]]);
//     return ChatPreview(
//       id: index,
//       type: chatTypes[random.nextInt(chatTypes.length)],
//       title: chatNamesExample[index],
//       createdBy: users[random.nextInt(users.length)],
//       createdAt: DateTime.now().subtract(Duration(
//         days: random.nextInt(80) + 20, // от 20 до 100 дней назад
//         hours: random.nextInt(24), // от 0 до 24 часов
//         minutes: random.nextInt(60), // от 0 до 60 минут
//       )),
//       lastMessageText: messageExample.length > index ? messageExample[index] : null,
//       lastMessageTime: messageExample.length > index ? DateTime.now().subtract(Duration(
//         days: random.nextInt(15), // от 0 до 15 дней назад
//         hours: random.nextInt(24), // от 0 до 24 часов
//         minutes: random.nextInt(60), // от 0 до 60 минут
//       )) : null,
//       lastMessageSenderId: random.nextInt(15),
//       folders: folders,
//     );
//   });
// }
//
// List<int> generateRandomUniqueNumbers(int n, int x) {
//   if (n > x + 1) {
//     throw ArgumentError("n должно быть меньше или равно x + 1");
//   }
//
//   // Создаем список чисел от 0 до x
//   List<int> numbers = List.generate(x + 1, (i) => i);
//
//   // Перемешиваем список
//   final random = Random();
//   for (int i = numbers.length - 1; i > 0; i--) {
//     int j = random.nextInt(i + 1);
//     // Меняем местами элементы
//     int temp = numbers[i];
//     numbers[i] = numbers[j];
//     numbers[j] = temp;
//   }
//
//   // Возвращаем первые n элементов
//   return numbers.sublist(0, n);
// }