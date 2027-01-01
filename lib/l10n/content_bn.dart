// The religious words of the app in Bangla, by their English. Not yet reviewed
// by a scholar. The meanings of Quran verses are the Rowwad Translation
// Center's, v1.1.4 (bengali_rwwad on QuranEnc.com): change nothing in them.
// The rest is our own.

const contentBn = <String, String>{
  // amol
  'Morning dhikr': 'সকালের যিকির',
  'After Fajr': 'ফজরের পর',
  'Five short duas said in the morning.': 'সকালে পড়ার পাঁচটি ছোট দোয়া।',
  'The day begins with remembrance.': 'আল্লাহর স্মরণ দিয়ে দিন শুরু হয়।',
  '20 minutes after Fajr': 'ফজরের ২০ মিনিট পরে',
  'Dhikr sets, with a counter': 'যিকিরের সেট, গোনার ব্যবস্থাসহ',
  'Evening dhikr': 'সন্ধ্যার যিকির',
  'After Asr, until Maghrib': 'আসরের পর, মাগরিব পর্যন্ত',
  'Six short duas said in the evening.': 'সন্ধ্যায় পড়ার ছয়টি ছোট দোয়া।',
  'Protection for the night, and words the Prophet ﷺ said each evening.':
      'রাতের জন্য সুরক্ষা, আর নবী ﷺ প্রতি সন্ধ্যায় যা পড়তেন।',
  '20 minutes after Asr': 'আসরের ২০ মিনিট পরে',
  'Dhikr after prayer': 'নামাজের পরের যিকির',
  'After each salam': 'প্রতি সালামের পর',
  'Ask forgiveness three times, say a short dua, then say SubhanAllah, Alhamdulillah and Allahu akbar 33 times each.': 'তিনবার ইস্তিগফার করুন, একটি ছোট দোয়া পড়ুন, তারপর সুবহানাল্লাহ, আলহামদুলিল্লাহ ও আল্লাহু আকবার ৩৩ বার করে পড়ুন।',
  'Your sins are forgiven, even if they are as many as the foam of the sea.':
      'সমুদ্রের ফেনার মতো অনেক হলেও আপনার গুনাহ মাফ হয়ে যায়।',
  'Comes with the prayer times': 'নামাজের সময়ের সাথে আসে',
  'Sleep dhikr': 'ঘুমের যিকির',
  'Before sleep': 'ঘুমের আগে',
  'Ayat al-Kursi, the last verses of al-Baqarah, three surahs and tasbih.':
      'আয়াতুল কুরসি, সূরা বাকারার শেষ আয়াতগুলো, তিনটি সূরা ও তাসবিহ।',
  'Allah protects you until morning.':
      'আল্লাহ সকাল পর্যন্ত আপনাকে হেফাজত করেন।',
  '1 hour after Isha': 'ইশার ১ ঘণ্টা পরে',
  'Tahajjud': 'তাহাজ্জুদ',
  'Night, best in the last third': 'রাতে, শেষ তৃতীয়াংশে সবচেয়ে ভালো',
  'Sleep, then get up and pray two rakahs at a time, then make dua.':
      'ঘুম থেকে উঠে দুই রাকাত করে নামাজ পড়ুন, তারপর দোয়া করুন।',
  'It is the best prayer after the obligatory ones. In the last third of the night Allah answers those who call on Him.': 'ফরজের পর এটি সবচেয়ে উত্তম নামাজ। রাতের শেষ তৃতীয়াংশে যারা আল্লাহকে ডাকে, তিনি তাদের ডাকে সাড়া দেন।',
  'At the last third of the night': 'রাতের শেষ তৃতীয়াংশে',
  'Daily prayer': 'প্রতিদিনের নামাজ',
  'Witr': 'বিতর',
  'After Isha until Fajr': 'ইশার পর থেকে ফজর পর্যন্ত',
  'Make witr (an odd number of rakahs) your last prayer of the night. Pray it before you sleep if you may not wake up.': 'বিতর (বেজোড় রাকাত) দিয়ে রাতের নামাজ শেষ করুন। উঠতে না পারার ভয় থাকলে ঘুমানোর আগেই পড়ে নিন।',
  'It is the last prayer of the night.': 'এটি রাতের শেষ নামাজ।',
  '30 minutes after Isha': 'ইশার ৩০ মিনিট পরে',
  '12 rakahs of sunnah (rawatib)': '১২ রাকাত সুন্নাত (রাওয়াতিব)',
  'Around the five prayers': 'পাঁচ ওয়াক্ত নামাজের আগে-পরে',
  'Pray 12 voluntary rakahs over the day and night.':
      'দিনে-রাতে ১২ রাকাত সুন্নাত পড়ুন।',
  'Allah builds a house in Paradise for whoever prays them.':
      'যে পড়ে, আল্লাহ তার জন্য জান্নাতে একটি ঘর বানান।',
  'Two rakahs before Fajr': 'ফজরের আগে দুই রাকাত',
  'Between Fajr adhan and the fard': 'ফজরের আজান ও ফরজের মাঝে',
  'Pray two short rakahs. The Prophet ﷺ recited al-Kafirun and al-Ikhlas in them.':
      'সংক্ষেপে দুই রাকাত পড়ুন। নবী ﷺ এতে সূরা কাফিরুন ও ইখলাস পড়তেন।',
  'These two rakahs are better than this world and everything in it.':
      'এই দুই রাকাত দুনিয়া ও এর সব কিছুর চেয়ে উত্তম।',
  'Four before and four after Dhuhr': 'যোহরের আগে চার ও পরে চার',
  'Before and after Dhuhr': 'যোহরের আগে ও পরে',
  'Pray four rakahs before Dhuhr and four after it.':
      'যোহরের আগে চার রাকাত ও পরে চার রাকাত পড়ুন।',
  'Whoever keeps them up is kept away from the Fire.':
      'যে নিয়মিত পড়ে, তাকে জাহান্নাম থেকে দূরে রাখা হয়।',
  'Four before Asr': 'আসরের আগে চার রাকাত',
  'Before Asr': 'আসরের আগে',
  'Pray four rakahs before the obligatory prayer.':
      'ফরজ নামাজের আগে চার রাকাত পড়ুন।',
  'The Prophet ﷺ asked Allah to have mercy on whoever prays them.':
      'যে এটি পড়ে, তার জন্য নবী ﷺ আল্লাহর রহমত চেয়েছেন।',
  'Duha': 'দুহা (চাশত)',
  'After sunrise until before noon': 'সূর্যোদয়ের পর থেকে দুপুরের আগ পর্যন্ত',
  'Pray at least two rakahs between sunrise and noon.':
      'সূর্যোদয় ও দুপুরের মাঝে অন্তত দুই রাকাত পড়ুন।',
  'They count as the charity due for every joint of your body.':
      'শরীরের প্রতিটি জোড়ার যে সদকা পাওনা, এতে তা আদায় হয়।',
  '2 hours after sunrise': 'সূর্যোদয়ের ২ ঘণ্টা পরে',
  'Sit in dhikr after Fajr, then two rakahs':
      'ফজরের পর বসে যিকির, তারপর দুই রাকাত',
  'Fajr until after sunrise': 'ফজর থেকে সূর্যোদয়ের পর পর্যন্ত',
  'Pray Fajr in congregation, sit and remember Allah until the sun has risen, then pray two rakahs.': 'জামাতে ফজর পড়ুন, সূর্য ওঠা পর্যন্ত বসে আল্লাহকে স্মরণ করুন, তারপর দুই রাকাত পড়ুন।',
  'The reward is like that of a Hajj and an Umrah.':
      'এর সওয়াব একটি হজ ও ওমরার মতো।',
  'Prayer between adhan and iqamah': 'আজান ও ইকামতের মাঝের নামাজ',
  'Between the two calls': 'দুই ডাকের মাঝে',
  'Pray two rakahs if you wish.': 'চাইলে দুই রাকাত পড়ুন।',
  'This prayer is for whoever wishes to pray it.':
      'যার ইচ্ছা হয়, এই নামাজ তার জন্য।',
  'Dua between adhan and iqamah': 'আজান ও ইকামতের মাঝের দোয়া',
  'Make dua.': 'দোয়া করুন।',
  'A dua made at this time is not turned away.':
      'এই সময়ের দোয়া ফিরিয়ে দেওয়া হয় না।',
  'Answer the adhan, then salawat and dua': 'আজানের জবাব, তারপর দরুদ ও দোয়া',
  'At every adhan': 'প্রতি আজানে',
  'Repeat the words of the adhan, send salawat on the Prophet ﷺ, then ask Allah to give him al-wasilah, a high place in Paradise.': 'আজানের কথাগুলো সাথে সাথে বলুন, নবী ﷺ-এর ওপর দরুদ পড়ুন, তারপর আল্লাহর কাছে তাঁর জন্য ওসিলা চান, যা জান্নাতের এক উঁচু স্থান।',
  'Whoever does this will have the Prophet’s ﷺ intercession.':
      'যে এটি করে, সে নবী ﷺ-এর শাফাআত পাবে।',
  'Prayer in congregation': 'জামাতে নামাজ',
  'Five daily prayers': 'পাঁচ ওয়াক্ত নামাজ',
  'Pray with others, in congregation.': 'সবার সাথে জামাতে নামাজ পড়ুন।',
  'It is 27 times better than praying alone. Praying Fajr in congregation is like praying the whole night.': 'একা পড়ার চেয়ে এটি ২৭ গুণ উত্তম। ফজর জামাতে পড়া সারা রাত নামাজ পড়ার মতো।',
  'First row and early arrival': 'প্রথম কাতার ও আগে আসা',
  'Come early and stand in the first row.': 'আগে আসুন, প্রথম কাতারে দাঁড়ান।',
  'If people knew its reward, they would draw lots to get it.':
      'মানুষ যদি এর সওয়াব জানত, তবে এটি পেতে লটারি করত।',
  'Two rakahs on entering the mosque': 'মসজিদে ঢুকে দুই রাকাত',
  'On entering, before sitting': 'ঢোকার পর, বসার আগে',
  'Pray two rakahs before you sit down.': 'বসার আগে দুই রাকাত পড়ুন।',
  'They are the greeting of the mosque.': 'এটি মসজিদের অভিবাদন।',
  'Two rakahs after wudu': 'ওযুর পর দুই রাকাত',
  'After wudu': 'ওযুর পর (তাহিয়্যাতুল ওযু)',
  'After wudu, pray as much as you are able to.':
      'ওযুর পর যতটুকু পারেন নামাজ পড়ুন।',
  'For this habit, the Prophet ﷺ heard Bilal’s footsteps ahead of him in Paradise.': 'এই অভ্যাসের কারণে নবী ﷺ জান্নাতে নিজের সামনে বিলালের পায়ের শব্দ শুনেছিলেন।',
  'Shahadah after wudu': 'ওযুর পর কালেমা শাহাদাত',
  'Say the testimony of faith (the shahadah).':
      'ঈমানের সাক্ষ্য (কালেমা শাহাদাত) পড়ুন।',
  'The eight gates of Paradise are opened for you.':
      'আপনার জন্য জান্নাতের আটটি দরজা খুলে দেওয়া হয়।',
  'Siwak': 'মিসওয়াক',
  'Before prayer and on waking at night': 'নামাজের আগে ও রাতে ঘুম থেকে উঠে',
  'Clean your teeth with a siwak.': 'মিসওয়াক দিয়ে দাঁত পরিষ্কার করুন।',
  'The Prophet ﷺ almost ordered it for every prayer, but did not want to make things hard.': 'নবী ﷺ প্রতি নামাজে এর আদেশ প্রায় দিয়েই ফেলতেন, কিন্তু মানুষের কষ্ট হোক তা চাননি।',
  'Extra dua in prostration': 'সিজদায় বাড়তি দোয়া',
  'In prostration': 'সিজদায়',
  'Make more dua while you are in prostration.':
      'সিজদায় থাকা অবস্থায় বেশি করে দোয়া করুন।',
  'A servant is closest to their Lord in prostration.':
      'সিজদায় বান্দা তার রবের সবচেয়ে কাছে থাকে।',
  'Istighfar 3 times, then Allahumma antas-salam':
      '৩ বার ইস্তিগফার, তারপর আল্লাহুম্মা আনতাস সালাম',
  'After salam': 'সালামের পর',
  'Say Astaghfirullah (I ask Allah to forgive me) three times, then say the dua.': 'তিনবার আস্তাগফিরুল্লাহ (আমি আল্লাহর কাছে ক্ষমা চাই) বলুন, তারপর দোয়াটি পড়ুন।',
  'The Prophet ﷺ did this when he finished a prayer.':
      'নবী ﷺ নামাজ শেষে এটি করতেন।',
  'After each prayer': 'প্রতি নামাজের পর',
  'Tasbih 33, 33, 33 and complete 100': 'তাসবিহ ৩৩, ৩৩, ৩৩ এবং ১০০ পূর্ণ করা',
  'Say SubhanAllah, Alhamdulillah and Allahu akbar 33 times each. Then complete 100 by saying La ilaha illallah once, with its full words.': 'সুবহানাল্লাহ, আলহামদুলিল্লাহ ও আল্লাহু আকবার ৩৩ বার করে পড়ুন। তারপর পুরো বাক্যে একবার লা ইলাহা ইল্লাল্লাহ পড়ে ১০০ পূর্ণ করুন।',
  'Al-Falaq and an-Nas': 'সূরা ফালাক ও নাস',
  'Recite both surahs after every prayer.':
      'প্রতি নামাজের পর দুটি সূরাই পড়ুন।',
  'The Prophet ﷺ told Uqbah ibn Amir to do this.':
      'নবী ﷺ উকবা ইবনে আমিরকে এটি করতে বলেছিলেন।',
  'Sayyid al-Istighfar': 'সাইয়িদুল ইস্তিগফার',
  'Morning and evening': 'সকাল ও সন্ধ্যা',
  'Say it once, believing in it firmly.': 'দৃঢ় বিশ্বাস নিয়ে একবার পড়ুন।',
  'Whoever says it and dies that day or night is among the people of Paradise.':
      'যে এটি পড়ে সেই দিন বা রাতে মারা যায়, সে জান্নাতিদের একজন।',
  'Three Quls, three times each': 'তিন কুল, তিনবার করে',
  'Recite al-Ikhlas, al-Falaq and an-Nas three times each.':
      'সূরা ইখলাস, ফালাক ও নাস তিনবার করে পড়ুন।',
  'They are enough to protect you from everything.':
      'সব কিছু থেকে হেফাজতের জন্য এগুলোই আপনার জন্য যথেষ্ট।',
  'Subhan Allahi wa bihamdihi, 100 times':
      'সুবহানাল্লাহি ওয়া বিহামদিহি, ১০০ বার',
  'Say it 100 times.': '১০০ বার পড়ুন।',
  'On the Day of Judgement, no one will bring anything better, except someone who said the same or more.': 'কিয়ামতের দিন এর চেয়ে উত্তম কিছু কেউ আনবে না, তবে যে এর সমান বা বেশি পড়েছে সে ছাড়া।',
  'Bismillahilladhi la yadurru, 3 times':
      'বিসমিল্লাহিল্লাযি লা ইয়াদুররু, ৩ বার',
  'Say it three times.': 'তিনবার পড়ুন।',
  'Nothing will harm the one who says it.':
      'যে এটি পড়ে, কোনো কিছু তার ক্ষতি করবে না।',
  'Morning and evening opening dua': 'সকাল-সন্ধ্যার শুরুর দোয়া',
  'Say the dua that begins, “We have reached the evening” or “We have reached the morning”.': 'যে দোয়াটি “আমরা সন্ধ্যায় উপনীত হলাম” বা “আমরা সকালে উপনীত হলাম” দিয়ে শুরু, সেটি পড়ুন।',
  'The Prophet ﷺ used to say it.': 'নবী ﷺ এটি পড়তেন।',
  'Radhitu billahi Rabban': 'রাদিতু বিল্লাহি রব্বা',
  'Say that you are pleased with Allah as your Lord, Islam as your religion and Muhammad ﷺ as your Prophet.': 'বলুন, আল্লাহকে রব, ইসলামকে দ্বীন ও মুহাম্মাদ ﷺ-কে নবী হিসেবে পেয়ে আপনি সন্তুষ্ট।',
  'Allah will surely please whoever says it.':
      'যে এটি পড়ে, আল্লাহ অবশ্যই তাকে সন্তুষ্ট করবেন।',
  'Allahumma afini fi badani, 3 times': 'আল্লাহুম্মা আফিনি ফি বাদানি, ৩ বার',
  'Ask Allah to keep your body, hearing and sight healthy.':
      'আল্লাহর কাছে শরীর, কান ও চোখের সুস্থতা চান।',
  'It is reported that the Prophet ﷺ used to say it.':
      'বর্ণিত আছে, নবী ﷺ এটি পড়তেন।',
  'A’udhu bi kalimatillah': 'আউযু বিকালিমাতিল্লাহ',
  'Evening': 'সন্ধ্যা',
  'Ask Allah to protect you by His perfect words.':
      'আল্লাহর পরিপূর্ণ কালিমার মাধ্যমে তাঁর আশ্রয় চান।',
  'You are protected from harm that night.':
      'সেই রাতে আপনি ক্ষতি থেকে নিরাপদ থাকেন।',
  'SubhanAllah adada khalqihi': 'সুবহানাল্লাহি আদাদা খালকিহি',
  'Morning': 'সকাল',
  'Say, three times, the short words the Prophet ﷺ taught Juwayriyah.': 'নবী ﷺ জুওয়াইরিয়া (রা.)-কে যে ছোট কথাগুলো শিখিয়েছিলেন, তা তিনবার পড়ুন।',
  'Said three times, they weigh more than a whole morning of dhikr.':
      'তিনবার পড়লে তা সকালভর যিকিরের চেয়েও ভারী।',
  'La ilaha illallah wahdahu, 100 times':
      'লা ইলাহা ইল্লাল্লাহু ওয়াহদাহু, ১০০ বার',
  'Once a day': 'দিনে একবার',
  'It is like freeing ten slaves, and it protects you from Shaytan that day.':
      'এটি দশজন গোলাম আজাদ করার মতো, আর সেদিন শয়তান থেকে আপনাকে রক্ষা করে।',
  'Any time in the day': 'দিনের যেকোনো সময়',
  'Istighfar 70 to 100 times': 'ইস্তিগফার ৭০ থেকে ১০০ বার',
  'Every day': 'প্রতিদিন',
  'Ask Allah to forgive you, many times.': 'আল্লাহর কাছে বারবার ক্ষমা চান।',
  'The Prophet ﷺ did this every day.': 'নবী ﷺ প্রতিদিন এটি করতেন।',
  'Salawat on the Prophet ﷺ': 'নবী ﷺ-এর ওপর দরুদ',
  'Send salawat: ask Allah to bless the Prophet ﷺ.':
      'দরুদ পড়ুন: নবী ﷺ-এর ওপর রহমতের জন্য আল্লাহর কাছে দোয়া করুন।',
  'For each one, Allah blesses you ten times.':
      'প্রতিটির জন্য আল্লাহ আপনাকে দশবার রহমত দেন।',
  'Subhan Allahi wa bihamdihi, Subhan Allahil Azim':
      'সুবহানাল্লাহি ওয়া বিহামদিহি, সুবহানাল্লাহিল আযিম',
  'Any time': 'যেকোনো সময়',
  'Say both phrases.': 'দুটি বাক্যই পড়ুন।',
  'They are light to say, heavy on the scale of good deeds and loved by Allah.':
      'এগুলো মুখে হালকা, সওয়াবের পাল্লায় ভারী এবং আল্লাহর কাছে প্রিয়।',
  'La hawla wa la quwwata illa billah':
      'লা হাওলা ওয়া লা কুওয়াতা ইল্লা বিল্লাহ',
  'Say it often.': 'বেশি বেশি পড়ুন।',
  'It is one of the treasures of Paradise.': 'এটি জান্নাতের অন্যতম ভাণ্ডার।',
  'Recite the Quran daily': 'প্রতিদিন কুরআন পড়া',
  'Read a set amount each day, even a small one.':
      'প্রতিদিন নির্দিষ্ট পরিমাণ পড়ুন, অল্প হলেও।',
  'You are rewarded for every letter.': 'প্রতিটি হরফের জন্য সওয়াব পাবেন।',
  'Daily charity': 'প্রতিদিনের সদকা',
  'Give something. If you cannot, do a kind act.':
      'কিছু দান করুন। না পারলে কোনো ভালো কাজ করুন।',
  'Every day an angel asks Allah to repay the one who gives.':
      'প্রতিদিন একজন ফেরেশতা দানকারীর জন্য আল্লাহর কাছে প্রতিদান চান।',
  'Sleep in a state of wudu': 'ওযু অবস্থায় ঘুমানো',
  'Bedtime': 'ঘুমের সময়',
  'Make wudu, lie on your right side and say the dua.':
      'ওযু করে ডান কাতে শুয়ে দোয়াটি পড়ুন।',
  'If you die that night, you die upon the true faith (fitrah).':
      'সেই রাতে মারা গেলে আপনি সত্য দ্বীনের (ফিতরাত) ওপর মারা যাবেন।',
  'Before sleep and at night': 'ঘুমের আগে ও রাতে',
  'Ayat al-Kursi': 'আয়াতুল কুরসি',
  'Recite it once.': 'একবার পড়ুন।',
  'Three Quls, blow and wipe': 'তিন কুল পড়ে ফুঁ দিয়ে হাত বোলানো',
  'Recite them into your cupped hands, blow into them, then wipe over your body. Do this three times.': 'দুই হাতের তালু একত্র করে তাতে পড়ুন, ফুঁ দিন, তারপর সারা শরীরে হাত বোলান। এভাবে তিনবার করুন।',
  'The Prophet ﷺ did this every night.': 'নবী ﷺ প্রতি রাতে এটি করতেন।',
  'Tasbih of Fatimah: 33, 33, 34': 'তাসবিহে ফাতিমি: ৩৩, ৩৩, ৩৪',
  'Say SubhanAllah 33 times, Alhamdulillah 33 times and Allahu akbar 34 times.': 'সুবহানাল্লাহ ৩৩ বার, আলহামদুলিল্লাহ ৩৩ বার ও আল্লাহু আকবার ৩৪ বার পড়ুন।',
  'The Prophet ﷺ said it is better for you than having a servant.':
      'নবী ﷺ বলেছেন, খাদেম থাকার চেয়ে এটি আপনার জন্য উত্তম।',
  'Dua for sleeping and waking': 'ঘুমানো ও জাগার দোয়া',
  'Bedtime and on waking': 'ঘুমের সময় ও জেগে ওঠার পর',
  'Say the short dua before you sleep, and the other one when you wake.':
      'ঘুমানোর আগে ছোট দোয়াটি পড়ুন, আর জেগে উঠে অন্যটি।',
  'The Prophet ﷺ used to say them.': 'নবী ﷺ এগুলো পড়তেন।',
  'Dust off the bed and say the dua': 'বিছানা ঝেড়ে দোয়া পড়া',
  'Shake out your bedding, then say the dua.':
      'বিছানা ঝেড়ে নিন, তারপর দোয়াটি পড়ুন।',
  'You do not know what has got into it since you left it.':
      'আপনি উঠে যাওয়ার পর তাতে কী ঢুকেছে, তা আপনি জানেন না।',
  'Surah al-Kafirun before sleep': 'ঘুমের আগে সূরা কাফিরুন',
  'Recite it, and go to sleep after finishing it.':
      'সূরাটি পড়ুন এবং শেষ করে ঘুমিয়ে পড়ুন।',
  'It is a clear rejection of worshipping anything besides Allah.':
      'এটি আল্লাহ ছাড়া অন্য কিছুর ইবাদত স্পষ্টভাবে প্রত্যাখ্যান করে।',
  'Last two verses of al-Baqarah': 'সূরা বাকারার শেষ দুই আয়াত',
  'Night': 'রাত',
  'Recite them.': 'আয়াত দুটি পড়ুন।',
  'They are enough for you that night.':
      'সেই রাতের জন্য এ দুটিই আপনার জন্য যথেষ্ট।',
  'Surah al-Mulk': 'সূরা মুলক',
  'Night, by common practice': 'রাতে, প্রচলিত আমল অনুযায়ী',
  'Recite its 30 verses.': 'এর ৩০টি আয়াত পড়ুন।',
  'It pleads for the one who recites it until they are forgiven.':
      'যে পড়ে, তাকে মাফ করা পর্যন্ত এটি তার জন্য সুপারিশ করে।',
  'Ten verses in night prayer': 'রাতের নামাজে দশ আয়াত',
  'Night prayer': 'রাতের নামাজ',
  'Recite at least ten verses in your prayer at night.':
      'রাতের নামাজে অন্তত দশ আয়াত পড়ুন।',
  'You will not be counted among the heedless.':
      'আপনাকে গাফিলদের মধ্যে গণ্য করা হবে না।',
  'Dhikr on waking in the night': 'রাতে ঘুম ভাঙলে যিকির',
  'On waking at night': 'রাতে ঘুম ভাঙলে',
  'Say the words of praise in the hadith, then make dua.':
      'হাদিসে বলা প্রশংসার কথাগুলো পড়ুন, তারপর দোয়া করুন।',
  'The dua is answered, and if you then make wudu and pray, the prayer is accepted.':
      'দোয়া কবুল হয়, আর এরপর ওযু করে নামাজ পড়লে সেই নামাজও কবুল হয়।',
  'Monday and Thursday fast': 'সোম ও বৃহস্পতিবারের রোজা',
  'Monday and Thursday': 'সোমবার ও বৃহস্পতিবার',
  'Fast on Mondays and Thursdays.': 'সোম ও বৃহস্পতিবার রোজা রাখুন।',
  'Deeds are presented to Allah on these days. The Prophet ﷺ was born on a Monday.':
      'এই দিনগুলোতে আল্লাহর কাছে আমল পেশ করা হয়। নবী ﷺ-এর জন্ম সোমবারে।',
  'The evening before': 'আগের সন্ধ্যা',
  'Weekly': 'সাপ্তাহিক',
  'Friday ghusl, perfume and early arrival': 'জুমার গোসল, সুগন্ধি ও আগে যাওয়া',
  'Friday before Jumuah': 'শুক্রবার জুমার আগে',
  'Take a full bath (ghusl), wear perfume, go early and listen to the khutbah quietly.':
      'পূর্ণ গোসল করুন, সুগন্ধি লাগান, আগে আগে যান এবং চুপ করে খুতবা শুনুন।',
  'Sins between this Friday and the next are forgiven.':
      'এই জুমা থেকে পরের জুমার মাঝের গুনাহ মাফ হয়।',
  'Thursday evening, then 2 hours before Jumuah':
      'বৃহস্পতিবার সন্ধ্যায়, তারপর জুমার ২ ঘণ্টা আগে',
  'More salawat on Friday': 'শুক্রবারে বেশি করে দরুদ',
  'Friday': 'শুক্রবার',
  'Send more salawat on the Prophet ﷺ.': 'নবী ﷺ-এর ওপর বেশি করে দরুদ পড়ুন।',
  'Your salawat is presented to him.': 'আপনার দরুদ তাঁর কাছে পেশ করা হয়।',
  'Friday morning': 'শুক্রবার সকাল',
  'The hour of accepted dua': 'দোয়া কবুলের সময়',
  'Friday, seek it after Asr': 'শুক্রবার, আসরের পর খুঁজুন',
  'Make dua in the last hour before Maghrib.':
      'মাগরিবের আগের শেষ ঘণ্টায় দোয়া করুন।',
  'There is an hour on Friday when Allah gives what a Muslim asks.':
      'শুক্রবারে এমন একটি সময় আছে, যখন মুসলিম যা চায় আল্লাহ তা দেন।',
  '1 hour before Maghrib on Friday': 'শুক্রবার মাগরিবের ১ ঘণ্টা আগে',
  'Surah al-Kahf on Friday': 'শুক্রবারে সূরা কাহফ',
  'Thursday Maghrib to Friday Maghrib':
      'বৃহস্পতিবার মাগরিব থেকে শুক্রবার মাগরিব',
  'Recite the surah.': 'সূরাটি পড়ুন।',
  'It gives you light from one Friday to the next.':
      'এটি এক জুমা থেকে পরের জুমা পর্যন্ত আপনাকে নূর দেয়।',
  'As-Sajdah and al-Insan in Friday Fajr': 'জুমার ফজরে সূরা সাজদাহ ও ইনসান',
  'Friday Fajr': 'শুক্রবারের ফজর',
  'Recite as-Sajdah in the first rakah and al-Insan in the second.':
      'প্রথম রাকাতে সূরা সাজদাহ ও দ্বিতীয় রাকাতে সূরা ইনসান পড়ুন।',
  'The Prophet ﷺ used to recite them.': 'নবী ﷺ এগুলো পড়তেন।',
  'Four rakahs after Jumuah': 'জুমার পর চার রাকাত',
  'After Jumuah': 'জুমার পর',
  'Pray four rakahs.': 'চার রাকাত পড়ুন।',
  'The Prophet ﷺ told us to.': 'নবী ﷺ আমাদের তা করতে বলেছেন।',
  'Do not single out Friday for fasting':
      'শুধু শুক্রবারকে রোজার জন্য বেছে নেবেন না',
  'If you fast on Friday, add the day before or after.':
      'শুক্রবারে রোজা রাখলে আগের বা পরের দিনও রাখুন।',
  'White Days fast (13, 14, 15)': 'আইয়ামে বীজের রোজা (১৩, ১৪, ১৫)',
  '13, 14 and 15 of each Hijri month': 'প্রতি হিজরি মাসের ১৩, ১৪ ও ১৫ তারিখ',
  'Fast these three days.': 'এই তিন দিন রোজা রাখুন।',
  'Fasting three days a month is like fasting all the time.':
      'মাসে তিন দিন রোজা রাখা সারা বছর রোজা রাখার মতো।',
  'Monthly': 'মাসিক',
  'Any three days a month': 'মাসের যেকোনো তিন দিন',
  'Any three days': 'যেকোনো তিন দিন',
  'Fast any three days of the month.': 'মাসের যেকোনো তিন দিন রোজা রাখুন।',
  'The Prophet ﷺ advised Abu Hurayrah to do this.':
      'নবী ﷺ আবু হুরায়রা (রা.)-কে এটি করতে উপদেশ দিয়েছিলেন।',
  'Dua on seeing the new moon': 'নতুন চাঁদ দেখার দোয়া',
  'First evening of the Hijri month': 'হিজরি মাসের প্রথম সন্ধ্যা',
  'Say the dua when you see the new crescent.':
      'নতুন চাঁদ দেখলে দোয়াটি পড়ুন।',
  'Fast of Dawud': 'দাউদ (আ.)-এর রোজা',
  'Every other day': 'এক দিন পরপর',
  'Fast one day and do not fast the next.':
      'এক দিন রোজা রাখুন, পরের দিন রাখবেন না।',
  'It is the voluntary fast that Allah loves most.':
      'এটি আল্লাহর কাছে সবচেয়ে প্রিয় নফল রোজা।',
  'Fasting in Muharram': 'মুহাররমের রোজা',
  'Muharram': 'মুহাররম',
  'Fast more than you usually do.':
      'সাধারণত যা রাখেন তার চেয়ে বেশি রোজা রাখুন।',
  'It is the best fasting after Ramadan.':
      'রমজানের পর এটিই সবচেয়ে উত্তম রোজা।',
  'Yearly: Muharram to Sha’ban': 'বার্ষিক: মুহাররম থেকে শাবান',
  'Ashura, with the 9th': 'আশুরা, ৯ তারিখসহ',
  '9 and 10 Muharram': '৯ ও ১০ মুহাররম',
  'Fast on both days.': 'দুই দিনই রোজা রাখুন।',
  'Fasting on Ashura expiates the sins of the year before.':
      'আশুরার রোজা আগের এক বছরের গুনাহ মুছে দেয়।',
  'The evening before, on both days': 'দুই দিনেই, আগের সন্ধ্যায়',
  'Fasting in Sha’ban': 'শাবানের রোজা',
  'Sha’ban': 'শাবান',
  'Fast often in this month.': 'এই মাসে বেশি বেশি রোজা রাখুন।',
  'The Prophet ﷺ fasted more in it than in any month except Ramadan.':
      'নবী ﷺ রমজান ছাড়া অন্য যেকোনো মাসের চেয়ে এ মাসে বেশি রোজা রাখতেন।',
  'The evening the month starts': 'মাস শুরুর সন্ধ্যায়',
  'Fast Ramadan with faith': 'ঈমানের সাথে রমজানের রোজা রাখুন',
  'Ramadan': 'রমজান',
  'Fast with faith, hoping for Allah’s reward.':
      'ঈমানের সাথে, আল্লাহর কাছে সওয়াবের আশায় রোজা রাখুন।',
  'Your past sins are forgiven.': 'আপনার আগের গুনাহ মাফ হয়ে যায়।',
  'Yearly: Ramadan': 'বার্ষিক: রমজান',
  'Tarawih': 'তারাবি',
  'Ramadan nights': 'রমজানের রাত',
  'Pray at night. If you can, stay with the imam until he finishes.':
      'রাতে নামাজ পড়ুন। পারলে ইমাম শেষ করা পর্যন্ত তাঁর সাথে থাকুন।',
  'Past sins are forgiven. Staying until the imam finishes counts as praying the whole night.': 'আগের গুনাহ মাফ হয়। ইমাম শেষ করা পর্যন্ত থাকলে সারা রাত নামাজ পড়া হিসেবে গণ্য হয়।',
  'Eat suhoor, and eat it late': 'সেহরি খান, আর দেরি করে খান',
  'Before Fajr': 'ফজরের আগে',
  'Eat something before Fajr.': 'ফজরের আগে কিছু খান।',
  'There is blessing in it.': 'এতে বরকত আছে।',
  'Break the fast at once, with dates': 'সাথে সাথে খেজুর দিয়ে ইফতার করুন',
  'Maghrib': 'মাগরিব',
  'Break your fast without delay, with dates or water.':
      'দেরি না করে খেজুর বা পানি দিয়ে ইফতার করুন।',
  'People stay upon good as long as they do not delay it.':
      'মানুষ যতদিন ইফতারে দেরি করবে না, ততদিন কল্যাণে থাকবে।',
  'Dua at iftar': 'ইফতারের দোয়া',
  'After breaking the fast': 'ইফতারের পর',
  'Say the dua that begins, “The thirst is gone”.':
      'যে দোয়াটি “পিপাসা মিটেছে” দিয়ে শুরু, সেটি পড়ুন।',
  'Ibn Umar reported that the Prophet ﷺ said it.':
      'ইবনে উমার (রা.) বর্ণনা করেছেন, নবী ﷺ এটি পড়তেন।',
  'Feed a fasting person': 'রোজাদারকে ইফতার করান',
  'Give a fasting person food to break their fast.':
      'রোজাদারকে ইফতারের খাবার দিন।',
  'You get the same reward as theirs, and theirs is not made less.':
      'আপনি তার সমান সওয়াব পাবেন, আর তার সওয়াব একটুও কমবে না।',
  'Quran and generosity in Ramadan': 'রমজানে কুরআন ও দানশীলতা',
  'Read and review the Quran, and give more in charity.':
      'কুরআন পড়ুন ও ঝালিয়ে নিন, আর বেশি করে দান করুন।',
  'The Prophet ﷺ reviewed the Quran with Jibril every night of Ramadan.':
      'নবী ﷺ রমজানের প্রতি রাতে জিবরিলের সাথে কুরআন পুনরাবৃত্তি করতেন।',
  'Umrah in Ramadan': 'রমজানে ওমরা',
  'Perform Umrah, if you are able to.': 'সামর্থ্য থাকলে ওমরা করুন।',
  'Its reward is equal to that of a Hajj.': 'এর সওয়াব একটি হজের সমান।',
  'Last ten nights and Laylat al-Qadr': 'শেষ দশ রাত ও লাইলাতুল কদর',
  '21 to 30 Ramadan, seek the odd nights':
      '২১ থেকে ৩০ রমজান, বেজোড় রাতগুলোতে খুঁজুন',
  'Pray more, wake your family, and look for Laylat al-Qadr in the odd nights.': 'বেশি করে নামাজ পড়ুন, পরিবারকে জাগান এবং বেজোড় রাতগুলোতে লাইলাতুল কদর খুঁজুন।',
  'Whoever prays on that night with faith, hoping for reward, has their past sins forgiven.': 'যে ঈমানের সাথে সওয়াবের আশায় সেই রাতে নামাজ পড়ে, তার আগের গুনাহ মাফ হয়।',
  'Before each odd night': 'প্রতিটি বেজোড় রাতের আগে',
  'Dua of Laylat al-Qadr': 'লাইলাতুল কদরের দোয়া',
  'Last ten nights': 'শেষ দশ রাত',
  'Say the dua the Prophet ﷺ taught Aishah, asking Allah to pardon you.': 'নবী ﷺ আয়েশা (রা.)-কে যে দোয়া শিখিয়েছিলেন, তা পড়ে আল্লাহর কাছে ক্ষমা চান।',
  'The Prophet ﷺ told her to say it on that night.':
      'নবী ﷺ তাঁকে সেই রাতে এটি পড়তে বলেছিলেন।',
  'Comes with the last ten nights': 'শেষ দশ রাতের সাথে আসে',
  'Itikaf': 'ইতিকাফ',
  'Last ten days of Ramadan': 'রমজানের শেষ দশ দিন',
  'Stay in the mosque to worship (itikaf).':
      'ইবাদতের জন্য মসজিদে অবস্থান করুন (ইতিকাফ)।',
  'The Prophet ﷺ did this every year until he passed away.':
      'নবী ﷺ ইন্তেকাল পর্যন্ত প্রতি বছর এটি করতেন।',
  'Zakat al-Fitr': 'যাকাতুল ফিতর (ফিতরা)',
  'Before the Eid prayer': 'ঈদের নামাজের আগে',
  'Give it for each person in your household, before the Eid prayer.':
      'ঈদের নামাজের আগে পরিবারের প্রত্যেকের পক্ষ থেকে আদায় করুন।',
  'It is an obligation on every Muslim.': 'এটি প্রত্যেক মুসলিমের ওপর ওয়াজিব।',
  'Eid al-Fitr: eat dates first': 'ঈদুল ফিতর: আগে খেজুর খান',
  'Eat an odd number of dates before you go to pray.':
      'নামাজে যাওয়ার আগে বেজোড় সংখ্যক খেজুর খান।',
  'The Prophet ﷺ did this.': 'নবী ﷺ এটি করতেন।',
  'Yearly: Shawwal to Dhul Hijjah': 'বার্ষিক: শাওয়াল থেকে যিলহজ',
  'Eid prayer, and return by another road': 'ঈদের নামাজ, আর অন্য পথে ফেরা',
  'Both Eids': 'দুই ঈদে',
  'Attend with your family, then go home by a different road.':
      'পরিবার নিয়ে যান, তারপর ভিন্ন পথে বাড়ি ফিরুন।',
  'Six fasts of Shawwal': 'শাওয়ালের ছয় রোজা',
  'Any six days after 1 Shawwal': '১ শাওয়ালের পরের যেকোনো ছয় দিন',
  'Fast six days in Shawwal.': 'শাওয়ালে ছয় দিন রোজা রাখুন।',
  'With Ramadan, it is like fasting all year.':
      'রমজানের সাথে মিলিয়ে এটি সারা বছর রোজা রাখার মতো।',
  'The evening after Eid': 'ঈদের পরের সন্ধ্যায়',
  'First ten days of Dhul Hijjah': 'যিলহজের প্রথম দশ দিন',
  '1 to 10 Dhul Hijjah': '১ থেকে ১০ যিলহজ',
  'Do more good deeds, and fast on the first nine days.':
      'বেশি করে নেক আমল করুন, আর প্রথম নয় দিন রোজা রাখুন।',
  'Good deeds on these days are better than on any others.':
      'এই দিনগুলোর নেক আমল অন্য যেকোনো দিনের চেয়ে উত্তম।',
  'The evening they start': 'দিনগুলো শুরুর সন্ধ্যায়',
  'Day of Arafah fast': 'আরাফার দিনের রোজা',
  '9 Dhul Hijjah': '৯ যিলহজ',
  'Fast on this day, if you are not on Hajj.':
      'হজে না থাকলে এই দিন রোজা রাখুন।',
  'It expiates the sins of the year before and the year after.':
      'এটি আগের এক বছর ও পরের এক বছরের গুনাহ মুছে দেয়।',
  '2 days before, and the evening before': '২ দিন আগে, আর আগের সন্ধ্যায়',
  'Dua on the Day of Arafah': 'আরাফার দিনের দোয়া',
  'Make dua, and often say La ilaha illallah with its full words.':
      'দোয়া করুন, আর পুরো বাক্যে বেশি করে লা ইলাহা ইল্লাল্লাহ পড়ুন।',
  'The best dua is the dua of this day.': 'সবচেয়ে উত্তম দোয়া এই দিনের দোয়া।',
  'Do not cut hair or nails before sacrifice': 'কোরবানির আগে চুল-নখ না কাটা',
  '1 Dhul Hijjah until the sacrifice': '১ যিলহজ থেকে কোরবানি পর্যন্ত',
  'If you plan to sacrifice an animal, do not cut your hair or nails until you have done it.':
      'পশু কোরবানির নিয়ত থাকলে কোরবানি না করা পর্যন্ত চুল বা নখ কাটবেন না।',
  'The Prophet ﷺ told the one who will sacrifice to do this.':
      'যে কোরবানি করবে, নবী ﷺ তাকে এটি করতে বলেছেন।',
  'Udhiyah (sacrifice)': 'কোরবানি (উযহিয়া)',
  '10 to 12 or 13 Dhul Hijjah': '১০ থেকে ১২ বা ১৩ যিলহজ',
  'Sacrifice an animal after the Eid prayer.':
      'ঈদের নামাজের পর পশু কোরবানি করুন।',
  'Eid al-Adha: eat after the prayer': 'ঈদুল আযহা: নামাজের পর খান',
  '10 Dhul Hijjah': '১০ যিলহজ',
  'Do not eat until after the Eid prayer.': 'ঈদের নামাজের আগে কিছু খাবেন না।',
  'Dhikr in the days of Tashriq': 'আইয়ামে তাশরিকের যিকির',
  '11, 12, 13 Dhul Hijjah': '১১, ১২, ১৩ যিলহজ',
  'Say takbir and other dhikr. Do not fast on these days.':
      'তাকবির ও অন্যান্য যিকির পড়ুন। এই দিনগুলোতে রোজা রাখবেন না।',
  'They are days of eating, drinking and remembering Allah.':
      'এগুলো খাওয়া, পান করা ও আল্লাহকে স্মরণ করার দিন।',
  'No fasting on the two Eids': 'দুই ঈদে রোজা নেই',
  '1 Shawwal, 10 Dhul Hijjah': '১ শাওয়াল, ১০ যিলহজ',
  'Do not fast.': 'রোজা রাখবেন না।',
  'Istikhara': 'ইস্তিখারা',
  'Before a decision': 'কোনো সিদ্ধান্তের আগে',
  'Pray two rakahs, then say the dua.':
      'দুই রাকাত নামাজ পড়ুন, তারপর দোয়াটি পড়ুন।',
  'You ask Allah to choose what is best for you.':
      'আপনার জন্য যা সবচেয়ে ভালো, আল্লাহ যেন তা বেছে দেন, এই প্রার্থনা করেন।',
  'On occasion': 'বিশেষ সময়ে',
  'Prayer of repentance': 'তওবার নামাজ',
  'After a sin': 'কোনো গুনাহের পর',
  'Make wudu, pray two rakahs and ask Allah to forgive you.':
      'ওযু করে দুই রাকাত নামাজ পড়ুন এবং আল্লাহর কাছে ক্ষমা চান।',
  'Allah forgives.': 'আল্লাহ ক্ষমা করেন।',
  'Eclipse prayer': 'গ্রহণের নামাজ',
  'During an eclipse': 'সূর্য বা চন্দ্রগ্রহণের সময়',
  'Pray, make dua and give in charity.': 'নামাজ পড়ুন, দোয়া করুন ও দান করুন।',
  'Dua when it rains': 'বৃষ্টির সময়ের দোয়া',
  'When it rains': 'বৃষ্টি হলে',
  'Ask Allah to make it a rain that brings good.':
      'আল্লাহর কাছে চান, এটি যেন কল্যাণকর বৃষ্টি হয়।',
  'The Prophet ﷺ used to say this.': 'নবী ﷺ এটি বলতেন।',
  'Travel dua': 'সফরের দোয়া',
  'On setting out': 'রওনা হওয়ার সময়',
  'Say Allahu akbar three times, then the dua.':
      'তিনবার আল্লাহু আকবার বলুন, তারপর দোয়াটি পড়ুন।',
  'Dhikr on entering and leaving home': 'ঘরে ঢোকা ও বের হওয়ার যিকির',
  'At the door': 'দরজায়',
  'Say Allah’s name when you go in. Say the dua when you go out.':
      'ঢোকার সময় আল্লাহর নাম নিন। বের হওয়ার সময় দোয়াটি পড়ুন।',
  'It keeps Shaytan away.': 'এটি শয়তানকে দূরে রাখে।',
  'Dua on entering and leaving the mosque': 'মসজিদে ঢোকা ও বের হওয়ার দোয়া',
  'Ask Allah for mercy when you go in, and for His bounty when you come out.':
      'ঢোকার সময় আল্লাহর রহমত চান, আর বের হওয়ার সময় তাঁর অনুগ্রহ।',
  'The Prophet ﷺ taught us to say these.':
      'নবী ﷺ আমাদের এগুলো পড়তে শিখিয়েছেন।',
  'Dua before and after eating': 'খাওয়ার আগে ও পরের দোয়া',
  'Meals': 'খাবারের সময়',
  'Say Bismillah and eat with your right hand. When you finish, praise Allah.':
      'বিসমিল্লাহ বলে ডান হাতে খান। খাওয়া শেষে আল্লাহর প্রশংসা করুন।',
  'Past sins are forgiven for the one who praises Allah after eating.':
      'খাওয়ার পর যে আল্লাহর প্রশংসা করে, তার আগের গুনাহ মাফ হয়।',
  'Dua before using the toilet': 'টয়লেটে যাওয়ার আগের দোয়া',
  'Before entering': 'ঢোকার আগে',
  'Ask Allah to protect you from evil and evil beings.':
      'আল্লাহর কাছে অনিষ্ট ও অনিষ্টকারী থেকে আশ্রয় চান।',
  'Dua at the end of a gathering': 'মজলিস শেষের দোয়া',
  'Before leaving': 'ওঠার আগে',
  'Say the dua that makes up for idle talk (kaffarah).':
      'অনর্থক কথার কাফফারা হয় এমন দোয়াটি পড়ুন।',
  'Idle talk in that gathering is forgiven.':
      'সেই মজলিসের অনর্থক কথা মাফ হয়ে যায়।',
  'Visit the sick': 'রোগী দেখতে যাওয়া',
  'When someone is ill': 'কেউ অসুস্থ হলে',
  'Go and see them.': 'তাকে দেখতে যান।',
  'Until you return, you are as if in a garden of Paradise.':
      'ফিরে না আসা পর্যন্ত আপনি যেন জান্নাতের বাগানে থাকেন।',
  'Funeral prayer and burial': 'জানাজা ও দাফন',
  'When someone dies': 'কেউ মারা গেলে',
  'Pray the funeral prayer, and stay until the burial.':
      'জানাজার নামাজ পড়ুন এবং দাফন পর্যন্ত থাকুন।',
  'The prayer earns one qirat, a reward like a great mountain. Staying until the burial earns two.': 'নামাজে এক কিরাত সওয়াব, যা বিশাল পাহাড়ের মতো। দাফন পর্যন্ত থাকলে দুই কিরাত।',
  'Visit graves': 'কবর জিয়ারত',
  'Visit them and remember the life after death.':
      'কবর জিয়ারত করুন, মৃত্যুর পরের জীবন স্মরণ করুন।',
  'It reminds you of the Hereafter.': 'এটি আখিরাতের কথা মনে করিয়ে দেয়।',
  'Keep family ties': 'আত্মীয়তার সম্পর্ক রক্ষা',
  'Call or visit your relatives.': 'আত্মীয়দের ফোন করুন বা দেখতে যান।',
  'Allah gives more provision and a longer life.':
      'আল্লাহ রিজিক বাড়িয়ে দেন ও আয়ু দীর্ঘ করেন।',
  'Aqiqah': 'আকিকা',
  '7th day after birth': 'জন্মের ৭ম দিনে',
  'For a newborn, sacrifice an animal, shave the head and give the child a name.':
      'নবজাতকের জন্য পশু জবাই করুন, মাথা মুণ্ডন করুন ও নাম রাখুন।',
  'The Prophet ﷺ taught this for a newborn.':
      'নবী ﷺ নবজাতকের জন্য এটি শিখিয়েছেন।',
  'Small and regular': 'অল্প ও নিয়মিত',
  'Always': 'সবসময়',
  'Choose a few amols that you can keep up.':
      'অল্প কয়েকটি আমল বেছে নিন, যা ধরে রাখতে পারবেন।',
  'The deeds Allah loves most are the regular ones, even if small.':
      'আল্লাহর কাছে সবচেয়ে প্রিয় আমল যা নিয়মিত করা হয়, অল্প হলেও।',
  'Principle': 'মূলনীতি',
  // zikr
  'After prayer': 'নামাজের পর',
  'Any prayer': 'যেকোনো নামাজ',
  'Astaghfirullah': 'আস্তাগফিরুল্লাহ',
  'I ask Allah to forgive me.': 'আমি আল্লাহর কাছে ক্ষমা চাই।',
  'Allahumma antas-salam': 'আল্লাহুম্মা আনতাস সালাম',
  'O Allah, You are Peace and peace comes from You. Blessed are You, Lord of majesty and honour.': 'হে আল্লাহ, আপনি শান্তিময় এবং আপনার থেকেই শান্তি আসে। হে মহিমা ও সম্মানের অধিকারী, আপনি বরকতময়।',
  'Subhan Allah': 'সুবহানাল্লাহ',
  'Glory be to Allah.': 'আল্লাহ পবিত্র।',
  'Alhamdu lillah': 'আলহামদুলিল্লাহ',
  'Praise be to Allah.': 'সকল প্রশংসা আল্লাহর।',
  'Allahu akbar': 'আল্লাহু আকবার',
  'Allah is the greatest.': 'আল্লাহ সর্বশ্রেষ্ঠ।',
  'La ilaha illallahu wahdahu': 'লা ইলাহা ইল্লাল্লাহু ওয়াহদাহু',
  'There is no god but Allah, alone, without partner. His is the kingdom and His is the praise, and He has power over all things.': 'আল্লাহ ছাড়া কোনো ইলাহ নেই, তিনি একক, তাঁর কোনো শরিক নেই। রাজত্ব তাঁরই, প্রশংসাও তাঁরই, আর তিনি সব কিছুর ওপর ক্ষমতাবান।',
  'Asbahna wa asbahal-mulku lillah': 'আসবাহনা ওয়া আসবাহাল মুলকু লিল্লাহ',
  'We have reached the morning, and the kingdom belongs to Allah.':
      'আমরা সকালে উপনীত হলাম, আর রাজত্ব আল্লাহর।',
  'O Allah, You are my Lord. There is no god but You. You created me and I am Your servant, and I keep my covenant and my promise to You as well as I can. I seek refuge in You from the evil of what I have done. I admit Your favour to me, and I admit my sin, so forgive me, for no one forgives sins but You.': 'হে আল্লাহ, আপনি আমার রব। আপনি ছাড়া কোনো ইলাহ নেই। আপনি আমাকে সৃষ্টি করেছেন, আমি আপনার বান্দা, আর আমি সাধ্যমতো আপনার সাথে করা অঙ্গীকার ও ওয়াদা রক্ষা করছি। আমি যা করেছি তার অনিষ্ট থেকে আপনার আশ্রয় চাই। আমার ওপর আপনার নেয়ামত স্বীকার করছি, আর আমার গুনাহ স্বীকার করছি। তাই আমাকে ক্ষমা করুন, কারণ আপনি ছাড়া কেউ গুনাহ ক্ষমা করে না।',
  'Al-Ikhlas, al-Falaq and an-Nas': 'সূরা ইখলাস, ফালাক ও নাস',
  'Read all three surahs, then tap once.':
      'তিনটি সূরাই পড়ুন, তারপর একবার চাপ দিন।',
  'Bismillahilladhi la yadurru': 'বিসমিল্লাহিল্লাযি লা ইয়াদুররু',
  'In the name of Allah, with whose name nothing on earth or in heaven can cause harm, and He is the All-Hearing, the All-Knowing.': 'আল্লাহর নামে, যাঁর নামের সাথে পৃথিবী বা আকাশের কোনো কিছু ক্ষতি করতে পারে না। আর তিনি সব শোনেন, সব জানেন।',
  'Subhan Allahi wa bihamdihi': 'সুবহানাল্লাহি ওয়া বিহামদিহি',
  'Glory be to Allah, and praise be to Him.':
      'আল্লাহ পবিত্র, আর সকল প্রশংসা তাঁর।',
  'After Asr': 'আসরের পর',
  'Amsayna wa amsal-mulku lillah': 'আমসাইনা ওয়া আমসাল মুলকু লিল্লাহ',
  'We have reached the evening, and the kingdom belongs to Allah. Praise be to Allah. There is no god but Allah, alone, without partner. His is the kingdom and His is the praise, and He has power over all things. My Lord, I ask You for the good of this night and the good of what comes after it, and I seek refuge in You from the evil of this night and the evil of what comes after it. My Lord, I seek refuge in You from laziness and from the hardship of old age. My Lord, I seek refuge in You from punishment in the Fire and punishment in the grave.': 'আমরা সন্ধ্যায় উপনীত হলাম, আর রাজত্ব আল্লাহর। সকল প্রশংসা আল্লাহর। আল্লাহ ছাড়া কোনো ইলাহ নেই, তিনি একক, তাঁর কোনো শরিক নেই। রাজত্ব তাঁরই, প্রশংসাও তাঁরই, আর তিনি সব কিছুর ওপর ক্ষমতাবান। হে আমার রব, আমি আপনার কাছে এই রাতের কল্যাণ ও এর পরের কল্যাণ চাই, আর এই রাতের অনিষ্ট ও এর পরের অনিষ্ট থেকে আপনার আশ্রয় চাই। হে আমার রব, আমি অলসতা ও বার্ধক্যের কষ্ট থেকে আপনার আশ্রয় চাই। হে আমার রব, আমি জাহান্নামের শাস্তি ও কবরের শাস্তি থেকে আপনার আশ্রয় চাই।',
  'A’udhu bi kalimatillahit-tammat': 'আউযু বিকালিমাতিল্লাহিত তাম্মাত',
  'I seek refuge in the perfect words of Allah from the evil of what He created.': 'আল্লাহ যা সৃষ্টি করেছেন তার অনিষ্ট থেকে আমি আল্লাহর পরিপূর্ণ কালিমার আশ্রয় চাই।',
  'After Isha': 'ইশার পর',
  'Allah: none has the right to be worshiped except Him, the Ever-Living, All-Sustaining. Neither drowsiness nor sleep overtakes Him. To Him belongs all that is in the heavens and all that is on earth. Who is there that can intercede with Him except with His permission? He knows what was before them and what will be after them, while they encompass nothing of His knowledge, except what He wills. His Kursī [i.e., footstool] extends over the heavens and earth, and the safeguarding of both does not weary Him, for He is the Most High, the Most Great. (Rowwad Translation Center)': 'আল্লাহ, তিনি ছাড়া কোনো সত্য ইলাহ নেই। তিনি চিরঞ্জীব, সর্বসত্তার রক্ষণাবেক্ষণকারী, ধারক। তাঁকে তন্দ্রাও স্পর্শ করতে পারে না, নিদ্রাও না। আসমানসমূহে যা রয়েছে ও জমিনে যা রয়েছে, সবই তাঁর । এমন কে আছে , যে তাঁর অনুমতি ব্যতীত তাঁর কাছে সুপারিশ করতে পারে ? তাদের সামনে ও পেছনে যা কিছু আছে, তিনি তা সবই জানেন। আর তিনি যা ইচ্ছে করেন তা ছাড়া তারা তাঁর জ্ঞানের কোনো কিছুকেই আয়ত্ত করতে পারে না। তাঁর ‘কুরসী’ আসমানসমূহ ও জমিনকে পরিব্যাপ্ত করে আছে। আর এ দুটোর রক্ষণাবেক্ষণ তাঁকে ক্লান্ত-পরিশ্রান্ত করে না। আর তিনি সুউচ্চ সুমহান। (রুওয়াদ অনুবাদ কেন্দ্র)',
  'The last two verses of al-Baqarah': 'সূরা বাকারার শেষ দুই আয়াত',
  'The Messenger believes in what has been sent down to him from his Lord, as do the believers. All of them believe in Allah, His angels, His Books, and His messengers, [saying], “We make no distinction between any of His messengers.” And they say, “We hear and obey. Grant us Your forgiveness, our Lord, and to You is the [final] destination.” Allah does not burden any soul beyond its capacity. In its favor is what it has earned, and against it is what it has incurred. “Our Lord, do not hold us accountable if we forget or fall into error. Our Lord, do not place on us a burden like the one You placed on those before us. Our Lord, do not burden us with that which we cannot bear. Pardon us, forgive us, and have mercy on us. You are our Protector, so give us victory over the disbelieving people.”': 'রাসূল (মুহাম্মাদ সাল্লাল্লাহু আলাইহি ওয়াসাল্লাম)-এর ওপর তাঁর রবের পক্ষ থেকে যা নাযিল করা হয়েছে, তিনি তাতে ঈমান এনেছেন; আর মুমিনরাও ঈমান এনেছেন। তাদের প্রত্যেকেই আল্লাহ, তাঁর ফিরিশতাগণ, তাঁর কিতাবসমূহ এবং তাঁর রাসূলগণের ওপর ঈমান এনেছেন। (তারা বলে:) আমরা তাঁর কোনো রাসূলের মধ্যে তারতম্য করি না। আর তারা বলে: আমরা শুনেছি ও আনুগত্য করেছি। হে আমাদের রব! আমরা আপনার ক্ষমা প্রার্থনা করি, আর আপনার কাছেই আমাদের প্রত্যাবর্তন। আল্লাহ কখনোই কাউকে তার সাধ্যাতীত কোনো দায়িত্ব চাপিয়ে দেন না। সে ভালো যা কিছু উপার্জন করে তার প্রতিফল তারই, আর মন্দ যা কামাই করে তার প্রতিফলও তার উপরই বর্তায়। ‘হে আমাদের রব! যদি আমরা কিছু ভুলে যাই অথবা ভুল করি তবে আপনি আমাদেরকে পাকড়াও করবেন না। ‘হে আমাদের রব! আমাদের পূর্ববর্তীগণের উপর যেমন বোঝা চাপিয়ে দিয়েছিলেন, আমাদের উপর তেমন বোঝা চাপিয়ে দিবেন না। হে আমাদের রব! আপনি আমাদেরকে এমন কিছু বহন করাবেন না যার সামর্থ্য আমাদের নাই। আমাদের গুনাহসমূহ মোচন করুন, আমাদেরকে ক্ষমা করুন এবং আমাদের প্রতি দয়া করুন। আপনিই তো আমাদের অভিভাবক। অতএব, কাফির সম্প্রদায়ের বিরুদ্ধে আমাদেরকে সাহায্য করুন।’',
  'Bismika Allahumma amutu wa ahya': 'বিসমিকা আল্লাহুম্মা আমুতু ওয়া আহইয়া',
  'In Your name, O Allah, I die and I live.':
      'হে আল্লাহ, আপনার নামে আমি মরি ও বাঁচি।',
  'Salawat': 'দরুদ',
  // dua-waking-and-night
  'Waking and night': 'জাগা ও রাত',
  'On waking': 'ঘুম থেকে উঠে',
  'When you wake up': 'যখন ঘুম থেকে জাগেন',
  'Praise be to Allah, who gave us life after He made us die, and to Him is the return.': 'সকল প্রশংসা আল্লাহর, যিনি আমাদের মৃত্যু দেওয়ার পর জীবন দিলেন, আর তাঁর কাছেই ফিরে যেতে হবে।',
  'Waking in the night': 'রাতে ঘুম ভাঙা',
  'When you wake during the night': 'রাতে ঘুম ভেঙে গেলে',
  'There is no god but Allah, alone, without partner. His is the kingdom and His is the praise, and He has power over all things. Praise be to Allah, glory be to Allah, there is no god but Allah, Allah is the greatest, and there is no power or strength except through Allah.': 'আল্লাহ ছাড়া কোনো ইলাহ নেই, তিনি একক, তাঁর কোনো শরিক নেই। রাজত্ব তাঁরই, প্রশংসাও তাঁরই, আর তিনি সব কিছুর ওপর ক্ষমতাবান। সকল প্রশংসা আল্লাহর, আল্লাহ পবিত্র, আল্লাহ ছাড়া কোনো ইলাহ নেই, আল্লাহ সর্বশ্রেষ্ঠ, আর আল্লাহর সাহায্য ছাড়া কোনো শক্তি ও সামর্থ্য নেই।',
  'The hadith adds: whoever then asks forgiveness or makes dua is answered.':
      'হাদিসে আরও আছে: এরপর যে ক্ষমা চায় বা দোয়া করে, তার দোয়া কবুল হয়।',
  // dua-bathroom-and-wudu
  'Bathroom and wudu': 'টয়লেট ও ওযু',
  'Before entering the toilet': 'টয়লেটে ঢোকার আগে',
  'Before you go in': 'ভেতরে যাওয়ার আগে',
  'O Allah, I seek refuge in You from all evil things and evil beings.':
      'হে আল্লাহ, আমি সকল অনিষ্ট ও অনিষ্টকারী থেকে আপনার আশ্রয় চাই।',
  'After leaving the toilet': 'টয়লেট থেকে বের হওয়ার পর',
  'When you come out': 'যখন বের হন',
  'I ask for Your forgiveness.': 'আমি আপনার ক্ষমা চাই।',
  'When wudu is complete': 'ওযু শেষ হলে',
  'I bear witness that there is no god but Allah, alone, without partner, and that Muhammad is His servant and messenger.': 'আমি সাক্ষ্য দিচ্ছি, আল্লাহ ছাড়া কোনো ইলাহ নেই, তিনি একক, তাঁর কোনো শরিক নেই, আর মুহাম্মাদ তাঁর বান্দা ও রাসূল।',
  'The hadith says the eight gates of Paradise are opened.':
      'হাদিসে আছে, জান্নাতের আটটি দরজা খুলে দেওয়া হয়।',
  // dua-clothes
  'Clothes': 'পোশাক',
  'Getting dressed': 'পোশাক পরা',
  'When you put clothes on': 'যখন পোশাক পরেন',
  'Praise be to Allah, who clothed me in this and gave it to me without any power or strength of mine.': 'সকল প্রশংসা আল্লাহর, যিনি আমাকে এটি পরালেন এবং আমার কোনো শক্তি ও সামর্থ্য ছাড়াই আমাকে তা দিলেন।',
  'New clothes': 'নতুন পোশাক',
  'First time you wear something': 'কোনো কিছু প্রথমবার পরলে',
  'O Allah, Yours is the praise. You clothed me in it. I ask You for its good and the good it was made for, and seek refuge in You from its harm and the harm it was made for.': 'হে আল্লাহ, সকল প্রশংসা আপনার। আপনিই আমাকে এটি পরিয়েছেন। আমি আপনার কাছে এর কল্যাণ ও যে কল্যাণের জন্য এটি তৈরি তা চাই, আর এর অনিষ্ট ও যে অনিষ্টের জন্য এটি তৈরি তা থেকে আপনার আশ্রয় চাই।',
  // dua-home
  'Home': 'ঘর',
  'Leaving home': 'ঘর থেকে বের হওয়া',
  'In the name of Allah. I rely on Allah. There is no power or strength except through Allah.': 'আল্লাহর নামে। আল্লাহর ওপর ভরসা করলাম। আল্লাহর সাহায্য ছাড়া কোনো শক্তি ও সামর্থ্য নেই।',
  'Leaving home, a second dua': 'ঘর থেকে বের হওয়ার আরেকটি দোয়া',
  'O Allah, I seek refuge in You from straying or being led astray, slipping or being made to slip, wronging or being wronged, acting foolishly or being treated so.': 'হে আল্লাহ, আমি আপনার আশ্রয় চাই পথভ্রষ্ট হওয়া বা পথভ্রষ্ট করা থেকে, পদস্খলিত হওয়া বা করানো থেকে, জুলুম করা বা জুলুমের শিকার হওয়া থেকে, মূর্খ আচরণ করা বা আমার সাথে তা করা থেকে।',
  // dua-adhan-and-mosque
  'Adhan and mosque': 'আজান ও মসজিদ',
  'While hearing the adhan': 'আজান শোনার সময়',
  'When the caller bears witness': 'মুয়াজ্জিন যখন সাক্ষ্য দেন',
  'I bear witness that there is no god but Allah, alone, without partner, and that Muhammad is His servant and messenger. I am pleased with Allah as Lord, Muhammad as messenger and Islam as religion.': 'আমি সাক্ষ্য দিচ্ছি, আল্লাহ ছাড়া কোনো ইলাহ নেই, তিনি একক, তাঁর কোনো শরিক নেই, আর মুহাম্মাদ তাঁর বান্দা ও রাসূল। আল্লাহকে রব, মুহাম্মাদকে রাসূল ও ইসলামকে দ্বীন হিসেবে পেয়ে আমি সন্তুষ্ট।',
  'Also repeat each phrase after the caller, but at “Come to prayer” and “Come to salvation” say: there is no might and no power except with Allah (Muslim 385). Then send salawat (Muslim 384).': 'মুয়াজ্জিনের সাথে সাথে প্রতিটি বাক্যও বলুন, তবে “নামাজের দিকে এসো” ও “কল্যাণের দিকে এসো” শুনে বলুন: আল্লাহর সাহায্য ছাড়া কোনো শক্তি ও সামর্থ্য নেই (মুসলিম ৩৮৫)। তারপর দরুদ পড়ুন (মুসলিম ৩৮৪)।',
  'After the adhan': 'আযানের পর',
  'When the adhan ends': 'আজান শেষ হলে',
  'O Allah, Lord of this perfect call and of the prayer about to begin, give Muhammad the wasilah and the high rank, and raise him to the praised place You promised him.': 'হে আল্লাহ, এই পরিপূর্ণ আহ্বান ও আসন্ন নামাজের রব, মুহাম্মাদকে ওসিলা ও উচ্চ মর্যাদা দান করুন, আর তাঁকে সেই প্রশংসিত স্থানে পৌঁছে দিন যার ওয়াদা আপনি তাঁকে দিয়েছেন।',
  'Some people add words at the end. They are not in this text.':
      'কেউ কেউ শেষে কিছু কথা যোগ করেন। সেগুলো এই পাঠে নেই।',
  'Entering the mosque': 'মসজিদে ঢুকে (তাহিয়্যাতুল মসজিদ)',
  'As you go in': 'ঢোকার সময়',
  'O Allah, open for me the doors of Your mercy.':
      'হে আল্লাহ, আমার জন্য আপনার রহমতের দরজাগুলো খুলে দিন।',
  'Leaving the mosque': 'মসজিদ থেকে বের হওয়া',
  'As you go out': 'বের হওয়ার সময়',
  'O Allah, I ask You for Your bounty.': 'হে আল্লাহ, আমি আপনার অনুগ্রহ চাই।',
  // dua-food-and-drink
  'Food and drink': 'খাবার ও পানীয়',
  'If you forgot Bismillah': 'বিসমিল্লাহ ভুলে গেলে',
  'While still eating': 'খাওয়ার মাঝখানে',
  'In the name of Allah, at its beginning and its end.':
      'শুরুতে ও শেষে আল্লাহর নামে।',
  'Before eating, say Bismillah and eat with the right hand (Bukhari 5376).':
      'খাওয়ার আগে বিসমিল্লাহ বলুন এবং ডান হাতে খান (বুখারি ৫৩৭৬)।',
  'After eating': 'খাওয়ার পর',
  'When you finish': 'খাওয়া শেষ হলে',
  'Praise be to Allah, who fed me this and gave it to me without any power or strength of mine.': 'সকল প্রশংসা আল্লাহর, যিনি আমাকে এটি খাওয়ালেন এবং আমার কোনো শক্তি ও সামর্থ্য ছাড়াই আমাকে তা দিলেন।',
  'After eating, a second dua': 'খাওয়ার পরের আরেকটি দোয়া',
  'When the food is taken away': 'খাবার সরিয়ে নেওয়ার সময়',
  'Much praise, pure and blessed, be to Allah: praise that is never enough, never abandoned and never something we can do without, our Lord.': 'আল্লাহর জন্য অনেক প্রশংসা, পবিত্র ও বরকতময়: এমন প্রশংসা যা কখনো যথেষ্ট হয় না, কখনো ছাড়া যায় না, যা থেকে আমরা কখনো অমুখাপেক্ষী হতে পারি না, হে আমাদের রব।',
  'For the one who fed you': 'যিনি খাওয়ালেন তাঁর জন্য',
  'When you are a guest': 'যখন আপনি মেহমান',
  'O Allah, bless them in what You have given them, forgive them and have mercy on them.': 'হে আল্লাহ, আপনি তাদের যা দিয়েছেন তাতে বরকত দিন, তাদের ক্ষমা করুন ও তাদের প্রতি দয়া করুন।',
  'After drinking milk': 'দুধ পানের পর',
  'After milk': 'দুধের পর',
  'O Allah, bless us in it and give us more of it.':
      'হে আল্লাহ, আমাদের জন্য এতে বরকত দিন এবং আমাদের আরও বেশি দিন।',
  'At iftar': 'ইফতারের সময়',
  'When you break the fast': 'যখন রোজা খোলেন',
  'The thirst is gone, the veins are wet, and the reward is sure, if Allah wills.':
      'পিপাসা মিটেছে, শিরাগুলো সিক্ত হয়েছে, আর আল্লাহ চাইলে সওয়াব নিশ্চিত।',
  // dua-travel
  'Travel': 'সফর',
  'Setting out': 'রওনা হওয়া',
  'Once seated, after Allahu akbar three times':
      'বাহনে বসার পর, তিনবার আল্লাহু আকবার বলে',
  'Glory to Him who made this serve us, when we could not have done it ourselves, and to our Lord we return. O Allah, on this journey we ask You for goodness, mindfulness and deeds that please You. Make it easy for us and shorten its distance. You are the companion on the road and the guardian of the family. I seek refuge in You from the hardship of travel, from sad sights, and from a bad return to wealth and family.': 'পবিত্র তিনি, যিনি একে আমাদের বশীভূত করেছেন, আমরা নিজেরা তা পারতাম না, আর আমাদের রবের কাছেই আমরা ফিরে যাব। হে আল্লাহ, এই সফরে আমরা আপনার কাছে কল্যাণ, তাকওয়া ও আপনার পছন্দের আমল চাই। আমাদের জন্য একে সহজ করুন ও এর দূরত্ব কমিয়ে দিন। আপনিই সফরের সঙ্গী ও পরিবারের রক্ষক। সফরের কষ্ট, দুঃখজনক দৃশ্য এবং সম্পদ ও পরিবারে খারাপ অবস্থায় ফেরা থেকে আমি আপনার আশ্রয় চাই।',
  'Coming home': 'বাড়ি ফেরা',
  'Said after the travel dua, on the way back':
      'ফেরার পথে সফরের দোয়ার পর পড়া হয়',
  'Returning, repenting, worshipping, and praising our Lord.':
      'আমরা ফিরছি, তওবা করছি, ইবাদত করছি, আর আমাদের রবের প্রশংসা করছি।',
  'Stopping somewhere': 'কোথাও থামা',
  'When you arrive or stay somewhere': 'কোথাও পৌঁছালে বা অবস্থান করলে',
  'Saying goodbye to a traveller': 'মুসাফিরকে বিদায় জানানো',
  'When someone leaves': 'কেউ রওনা হলে',
  'I leave your religion, your trust and the last of your deeds in the care of Allah.':
      'আমি আপনার দ্বীন, আমানত ও শেষ আমল আল্লাহর হেফাজতে সঁপে দিলাম।',
  // dua-people
  'People': 'মানুষ',
  'When you sneeze': 'যখন হাঁচি দেন',
  'You say': 'আপনি বলবেন',
  'When someone else sneezes': 'অন্য কেউ হাঁচি দিলে',
  'You reply': 'আপনি জবাব দেবেন',
  'May Allah have mercy on you.': 'আল্লাহ আপনার ওপর রহম করুন।',
  'Only when they praised Allah.': 'কেবল তখনই, যখন সে আল্লাহর প্রশংসা করে।',
  'Answering the reply': 'জবাবের উত্তর',
  'The one who sneezed says': 'যিনি হাঁচি দিয়েছেন তিনি বলবেন',
  'May Allah guide you and put your affairs right.':
      'আল্লাহ আপনাদের হিদায়াত দিন এবং আপনাদের অবস্থা ভালো করুন।',
  'Thanking someone': 'কাউকে ধন্যবাদ জানানো',
  'When someone does you good': 'কেউ আপনার উপকার করলে',
  'May Allah reward you with good.': 'আল্লাহ আপনাকে উত্তম প্রতিদান দিন।',
  'For a newly married couple': 'নবদম্পতির জন্য',
  'When congratulating': 'অভিনন্দন জানানোর সময়',
  'May Allah bless you, send blessings upon you, and join you both in good.': 'আল্লাহ আপনাকে বরকত দিন, আপনার ওপর বরকত বর্ষণ করুন এবং আপনাদের দুজনকে কল্যাণের সাথে একত্র রাখুন।',
  'Ending a gathering': 'মজলিস শেষ করা',
  'Before you get up': 'ওঠার আগে',
  'Glory and praise to You, O Allah. I bear witness that there is no god but You. I ask Your forgiveness and turn back to You.': 'হে আল্লাহ, আপনি পবিত্র এবং সকল প্রশংসা আপনার। আমি সাক্ষ্য দিচ্ছি, আপনি ছাড়া কোনো ইলাহ নেই। আমি আপনার ক্ষমা চাই এবং আপনার কাছেই ফিরে আসি।',
  // dua-illness-and-loss
  'Illness and loss': 'অসুস্থতা ও বিয়োগ',
  'Visiting the sick': 'রোগী দেখতে গিয়ে',
  'At the bedside': 'রোগীর পাশে',
  'Do not worry. It is a purification, if Allah wills.':
      'চিন্তা করবেন না। আল্লাহ চাইলে এটি গুনাহ থেকে পবিত্রকারী।',
  'For healing': 'আরোগ্যের জন্য',
  'With the right hand on the place': 'ব্যথার জায়গায় ডান হাত রেখে',
  'O Allah, Lord of people, take away the harm. Heal, for You are the healer. There is no healing but Yours, a healing that leaves no illness behind.': 'হে আল্লাহ, মানুষের রব, কষ্ট দূর করুন। আরোগ্য দিন, আপনিই আরোগ্যদাতা। আপনার আরোগ্য ছাড়া কোনো আরোগ্য নেই, এমন আরোগ্য যা কোনো রোগ বাকি রাখে না।',
  'For the sick, seven times': 'রোগীর জন্য, সাতবার',
  'I ask Allah the Mighty, Lord of the mighty Throne, to heal you.':
      'আমি মহান আল্লাহ, মহান আরশের রবের কাছে চাই, তিনি আপনাকে আরোগ্য দিন।',
  'Say it seven times.': 'সাতবার পড়ুন।',
  'Pain in the body': 'শরীরে ব্যথা',
  'Hand on the place. Bismillah three times, then this seven times':
      'ব্যথার জায়গায় হাত রাখুন। তিনবার বিসমিল্লাহ, তারপর এটি সাতবার',
  'I seek refuge in Allah and His power from the harm I feel and fear.': 'আমি যে কষ্ট অনুভব করছি ও আশঙ্কা করছি, তা থেকে আল্লাহ ও তাঁর কুদরতের আশ্রয় চাই।',
  'It does not take the place of a doctor.': 'এটি ডাক্তারের বিকল্প নয়।',
  'When something is lost or someone dies': 'কিছু হারালে বা কেউ মারা গেলে',
  'In any loss': 'যেকোনো ক্ষতিতে',
  'We belong to Allah and to Him we return. O Allah, reward me in my loss and give me something better in its place.': 'আমরা আল্লাহর, আর তাঁর কাছেই ফিরে যাব। হে আল্লাহ, আমার এই বিপদে আমাকে সওয়াব দিন এবং এর বদলে আরও উত্তম কিছু দিন।',
  'Comforting the bereaved': 'শোকাহতকে সান্ত্বনা',
  'Said to the family': 'পরিবারকে বলা হয়',
  'What Allah took is His and what He gave is His, and everything has a set time with Him.': 'আল্লাহ যা নিয়েছেন তা তাঁরই, আর যা দিয়েছিলেন তাও তাঁরই। তাঁর কাছে প্রতিটি জিনিসের একটি নির্দিষ্ট সময় আছে।',
  'Visiting graves': 'কবর জিয়ারত',
  'On arriving': 'পৌঁছে',
  'Peace be upon you, people of these homes, believers and Muslims. We will join you, if Allah wills. I ask Allah for well-being for us and for you.': 'হে কবরবাসী মুমিন ও মুসলিমগণ, আপনাদের ওপর শান্তি বর্ষিত হোক। আল্লাহ চাইলে আমরাও আপনাদের সাথে মিলিত হব। আমি আল্লাহর কাছে আমাদের ও আপনাদের জন্য নিরাপত্তা চাই।',
  // dua-worry-and-hardship
  'Worry and hardship': 'দুশ্চিন্তা ও বিপদ',
  'Worry and grief': 'দুশ্চিন্তা ও দুঃখ',
  'O Allah, I seek refuge in You from worry and grief, from weakness and laziness, from cowardice and miserliness, from the weight of debt and from being overpowered by people.': 'হে আল্লাহ, আমি আপনার আশ্রয় চাই দুশ্চিন্তা ও দুঃখ থেকে, দুর্বলতা ও অলসতা থেকে, ভীরুতা ও কৃপণতা থেকে, ঋণের বোঝা ও মানুষের দাপট থেকে।',
  'In distress': 'বিপদে',
  'In a hard moment': 'কঠিন মুহূর্তে',
  'There is no god but Allah, the Mighty, the Forbearing. There is no god but Allah, Lord of the mighty Throne. There is no god but Allah, Lord of the heavens, Lord of the earth and Lord of the noble Throne.': 'মহান ও সহনশীল আল্লাহ ছাড়া কোনো ইলাহ নেই। মহান আরশের রব আল্লাহ ছাড়া কোনো ইলাহ নেই। আসমানসমূহের রব, জমিনের রব ও সম্মানিত আরশের রব আল্লাহ ছাড়া কোনো ইলাহ নেই।',
  'The dua of Yunus': 'ইউনুস (আ.)-এর দোয়া',
  'When there seems no way out': 'যখন কোনো পথ দেখা যায় না',
  'There is no god but You. Glory be to You. I have been one of the wrongdoers.':
      'আপনি ছাড়া কোনো ইলাহ নেই। আপনি পবিত্র। আমি তো জালিমদের একজন।',
  'Also Quran 21:87.': 'কুরআন ২১:৮৭-এও আছে।',
  'Debt': 'ঋণ',
  'O Allah, let what You made lawful be enough for me, without what You forbade, and by Your bounty let me need no one but You.': 'হে আল্লাহ, আপনি যা হারাম করেছেন তা ছাড়া হালাল দিয়েই আমার প্রয়োজন পূরণ করুন, আর আপনার অনুগ্রহে আপনি ছাড়া অন্য সবার থেকে আমাকে অমুখাপেক্ষী করুন।',
  'Anger': 'রাগ',
  'When you feel anger rise': 'যখন রাগ উঠতে থাকে',
  'I seek refuge in Allah from Shaytan, the rejected one.':
      'আমি বিতাড়িত শয়তান থেকে আল্লাহর আশ্রয় চাই।',
  // dua-weather-and-sky
  'Weather and sky': 'আবহাওয়া ও আকাশ',
  'While it rains': 'বৃষ্টি চলাকালে',
  'Make it a rain that brings good.': 'এটিকে কল্যাণকর বৃষ্টি করুন।',
  'After rain': 'বৃষ্টির পর',
  'When it has rained': 'বৃষ্টি হয়ে গেলে',
  'We were given rain by the bounty and mercy of Allah.':
      'আল্লাহর অনুগ্রহ ও রহমতে আমরা বৃষ্টি পেয়েছি।',
  'Too much rain': 'অতিবৃষ্টি',
  'When rain does harm': 'বৃষ্টিতে ক্ষতি হলে',
  'O Allah, around us and not upon us. O Allah, upon the hills, the small mountains, the valleys and where trees grow.': 'হে আল্লাহ, আমাদের আশেপাশে দিন, আমাদের ওপর নয়। হে আল্লাহ, টিলা, ছোট পাহাড়, উপত্যকা ও গাছ জন্মানোর জায়গাগুলোতে দিন।',
  'Strong wind': 'ঝোড়ো বাতাস',
  'When wind blows hard': 'জোরে বাতাস বইলে',
  'O Allah, I ask You for its good, the good in it and the good it was sent with, and seek refuge in You from its harm, the harm in it and the harm it was sent with.': 'হে আল্লাহ, আমি আপনার কাছে এর কল্যাণ, এতে যে কল্যাণ আছে ও যে কল্যাণ নিয়ে একে পাঠানো হয়েছে তা চাই, আর এর অনিষ্ট, এতে যে অনিষ্ট আছে ও যে অনিষ্ট নিয়ে একে পাঠানো হয়েছে তা থেকে আপনার আশ্রয় চাই।',
  'Seeing the new moon': 'নতুন চাঁদ দেখা',
  'When you see the crescent': 'যখন নতুন চাঁদ দেখেন',
  'O Allah, bring it over us with blessing and faith, safety and Islam. My Lord and your Lord is Allah.': 'হে আল্লাহ, এই চাঁদকে আমাদের ওপর বরকত ও ঈমান, নিরাপত্তা ও ইসলামের সাথে উদিত করুন। আমার ও তোমার রব আল্লাহ।',
  // dua-everyday-asking
  'Everyday asking': 'প্রতিদিনের প্রার্থনা',
  'Good in both worlds': 'দুই জগতের কল্যাণ',
  'O Allah, our Lord, give us good in this world and good in the next, and keep us from the punishment of the Fire.': 'হে আল্লাহ, আমাদের রব, আমাদের দুনিয়াতে কল্যাণ দিন, আখিরাতেও কল্যাণ দিন এবং জাহান্নামের শাস্তি থেকে রক্ষা করুন।',
  'The dua the Prophet ﷺ said most.': 'নবী ﷺ যে দোয়া সবচেয়ে বেশি পড়তেন।',
  'A firm heart': 'অটল অন্তর',
  'O Turner of hearts, keep my heart firm on Your religion.':
      'হে অন্তর পরিবর্তনকারী, আমার অন্তরকে আপনার দ্বীনের ওপর অটল রাখুন।',
  'Guidance': 'হিদায়াত',
  'O Allah, guide me and keep me straight.':
      'হে আল্লাহ, আমাকে হিদায়াত দিন ও সঠিক পথে রাখুন।',
  'Religion, life and what comes after': 'দ্বীন, দুনিয়া ও আখিরাত',
  'O Allah, set right my religion, which guards my affairs. Set right my world, where I live. Set right my next life, to which I return. Make life an increase for me in all good, and death a rest for me from all harm.': 'হে আল্লাহ, আমার দ্বীন ঠিক করে দিন, যা আমার সব বিষয়ের রক্ষাকবচ। আমার দুনিয়া ঠিক করে দিন, যেখানে আমার জীবন। আমার আখিরাত ঠিক করে দিন, যেখানে আমাকে ফিরতে হবে। জীবনকে আমার জন্য সব কল্যাণ বাড়ানোর উপায় করুন, আর মৃত্যুকে সব অনিষ্ট থেকে মুক্তি।',
  'Keeping blessings': 'নেয়ামত ধরে রাখা',
  'O Allah, I seek refuge in You from losing Your blessing, from a change in the well-being You gave, from Your sudden punishment and from all that angers You.': 'হে আল্লাহ, আমি আপনার আশ্রয় চাই আপনার নেয়ামত হারানো থেকে, আপনার দেওয়া সুস্থতা বদলে যাওয়া থেকে, আপনার হঠাৎ শাস্তি থেকে এবং আপনার সব অসন্তুষ্টি থেকে।',
  'At the end of each prayer': 'প্রতি নামাজের শেষে',
  'O Allah, help me to remember You, thank You and worship You well.': 'হে আল্লাহ, আপনার যিকির করতে, আপনার শোকর আদায় করতে ও উত্তমভাবে আপনার ইবাদত করতে আমাকে সাহায্য করুন।',
  'Laylat al-Qadr': 'লাইলাতুল কদর',
  'The last ten nights of Ramadan': 'রমজানের শেষ দশ রাত',
  'O Allah, You are forgiving and love to forgive, so forgive me.':
      'হে আল্লাহ, আপনি ক্ষমাশীল, ক্ষমা করতে ভালোবাসেন, তাই আমাকে ক্ষমা করুন।',
  // dua-from-the-quran
  'From the Quran': 'কুরআন থেকে',
  'Our Lord, give us good in this world and good in the Hereafter, and protect us from the punishment of the Fire.': 'হে আমাদের রব! আমাদেরকে দুনিয়াতে কল্যাণ দিন এবং আখেরাতেও কল্যাণ দিন এবং আমাদেরকে জাহান্নামের আগুনের শাস্তি থেকে রক্ষা করুন।',
  'Staying guided': 'হিদায়াতের ওপর থাকা',
  'Our Lord, do not let our hearts deviate after You have guided us, and grant us Your mercy; for You are the Munificent Bestower.': 'হে আমাদের রব, আপনি হিদায়াত দেওয়ার পর আমাদের অন্তরসমূহ বক্র করবেন না এবং আপনার পক্ষ থেকে আমাদেরকে রহমত দান করুন। নিশ্চয় আপনি মহান দাতা।',
  'The dua of Adam and Hawwa': 'আদম (আ.) ও হাওয়া (আ.)-এর দোয়া',
  'Asking forgiveness': 'ক্ষমা চাওয়া',
  'Our Lord, we have wronged ourselves; if You do not forgive us and have mercy upon us, we will surely be among the losers.': 'হে আমাদের রব ! আমরা নিজেদের প্রতি যুলম করেছি। আর আপনি যদি আমাদের ক্ষমা না করেন এবং দয়া না করেন, তাহলে অবশ্যই আমরা ক্ষতিগ্রস্তদের অন্তর্ভুক্ত হবো।',
  'Prayer and family': 'নামাজ ও পরিবার',
  'For yourself, parents and children': 'নিজের, বাবা-মা ও সন্তানের জন্য',
  'My Lord, make me steadfast in prayer and [likewise] some of my offspring. Our Lord, accept my supplication. Our Lord, forgive me, my parents, and the believers on the Day when the reckoning will take place.': 'হে আমার রব! আমাকে সালাত কায়িমকারী বানান এবং আমার বংশধরদের মধ্য থেকেও। হে আমাদের রব! আর আমার দু‘আ কবুল করুন। হে আমাদের রব! যেদিন হিসাব কায়িম হবে, (কিয়ামতের) সেদিন আপনি আমাকে, আমার পিতামাতাকে ও মু’মিনদেরকে ক্ষমা করে দিবেন।',
  'For your parents': 'বাবা-মায়ের জন্য',
  'My Lord, have mercy upon them as they raised me when I was small.': 'হে আমার রব, তাদের প্রতি দয়া করুন, যেভাবে শৈশবে তাঁরা (দয়া-মায়া দিয়ে) আমাকে লালনপালন করেছেন।',
  'Before something hard': 'কঠিন কিছুর আগে',
  'Exam, talk, interview': 'পরীক্ষা, বক্তব্য, সাক্ষাৎকার',
  'My Lord, reassure my heart for me, and ease my task for me, and loosen the knot from my tongue, so that they may understand my speech.': 'হে আমার রব, আপনি আমার বুক প্রশস্ত করে দিন। এবং আমার কাজকে আমার জন্য সহজ করে দিন। আর আমার জিহ্বার জড়তা দূর করে দিন। যাতে তারা আমার কথা বুঝতে পারে।',
  'For knowledge': 'জ্ঞানের জন্য',
  'Before study': 'পড়াশোনার আগে',
  'My Lord, increase me in knowledge.': 'হে আমার রব! আমার ইলম বৃদ্ধি করে দিন।',
  'For spouse and children': 'স্বামী/স্ত্রী ও সন্তানের জন্য',
  'Our Lord, let our spouses and children be a source of joy for us, and make us good examples for the righteous.': 'হে আমাদের রব! আপনি আমাদেরকে এমন স্ত্রী ও সন্তানাদি দান করুন, যারা (তাকওয়া ও সত্যের ওপর অটল থাকার কারণে) আমাদের চক্ষু শীতল করবে। আর আপনি আমাদেরকে মুত্তাকীদের নেতা বানিয়ে দিন।',
  'Trust': 'ভরসা',
  'When you are afraid': 'যখন ভয় পান',
  'Allah is Sufficient for us, and He is the best Disposer of affairs.':
      'আল্লাহই আমাদের জন্য যথেষ্ট এবং তিনি কতই না উত্তম কর্মবিধায়ক!',
  // dua-in-the-prayer
  'In the prayer': 'নামাজের ভেতরে',
  'Opening': 'সানা',
  'Glory and praise to You, O Allah. Blessed is Your name, high is Your majesty, and there is no god but You.': 'হে আল্লাহ, আপনি পবিত্র এবং সকল প্রশংসা আপনার। আপনার নাম বরকতময়, আপনার মর্যাদা সুউচ্চ, আর আপনি ছাড়া কোনো ইলাহ নেই।',
  'Opening, another wording': 'সানা, আরেকটি পাঠ',
  'O Allah, put as much distance between me and my sins as You put between east and west. O Allah, cleanse me of sins as a white garment is cleansed of dirt. O Allah, wash away my sins with water, snow and hail.': 'হে আল্লাহ, আমার ও আমার গুনাহের মধ্যে এমন দূরত্ব করে দিন, যেমন দূরত্ব পূর্ব ও পশ্চিমের মধ্যে করেছেন। হে আল্লাহ, সাদা কাপড় যেমন ময়লা থেকে পরিষ্কার করা হয়, তেমনি আমাকে গুনাহ থেকে পরিষ্কার করুন। হে আল্লাহ, পানি, বরফ ও শিলা দিয়ে আমার গুনাহ ধুয়ে দিন।',
  'Al-Fatiha': 'আল-ফাতিহা',
  'In the name of Allah, the Most Compassionate, the Most Merciful. All praise is due to Allah, the Lord of the worlds, the Most Compassionate, the Most Merciful, Master of the Day of Judgment. You alone we worship, and You alone we ask for help. Guide us to the straight path, the path of those whom You have blessed; not of those who incurred Your wrath, or of those who went astray.': 'পরম করুণাময় অতি দয়ালু আল্লাহর নামে। সকল প্রশংসা আল্লাহর জন্য, যিনি সৃষ্টিকুলের রব। পরম করুণাময়, অতি দয়ালু। বিচার দিবসের মালিক। আমরা শুধু আপনার ‘ইবাদাত করি এবং শুধু আপনার নিকট সাহায্য চাই। আপনি আমাদেরকে সরল পথের হিদায়াত দিন। তাদের পথ, যাদেরকে আপনি নি‘আমত দিয়েছেন; যাদের ওপর আপনার ক্রোধ আপতিত হয়নি এবং যারা পথভ্রষ্টও নয়।',
  'Bowing': 'রুকু',
  'Glory to my Lord, the Mighty.': 'আমার মহান রব পবিত্র।',
  'Bowing and prostration, another wording': 'রুকু ও সিজদা, আরেকটি পাঠ',
  'Glory and praise to You, O Allah, our Lord. O Allah, forgive me.': 'হে আল্লাহ, আমাদের রব, আপনি পবিত্র এবং সকল প্রশংসা আপনার। হে আল্লাহ, আমাকে ক্ষমা করুন।',
  'Rising from bowing': 'রুকু থেকে ওঠা',
  'Allah hears the one who praises Him.':
      'যে আল্লাহর প্রশংসা করে, আল্লাহ তা শোনেন।',
  'Standing after bowing': 'রুকুর পর দাঁড়িয়ে',
  'Our Lord, and Yours is the praise.': 'হে আমাদের রব, আর সকল প্রশংসা আপনার।',
  'Standing after bowing, longer': 'রুকুর পর দাঁড়িয়ে, দীর্ঘ পাঠ',
  'Our Lord, and Yours is the praise: praise that is plentiful, pure and blessed.':
      'হে আমাদের রব, আর সকল প্রশংসা আপনার: অনেক, পবিত্র ও বরকতময় প্রশংসা।',
  'Prostration': 'সিজদা',
  'Glory to my Lord, the Most High.': 'আমার সর্বোচ্চ রব পবিত্র।',
  'Prostration, another dua': 'সিজদা, আরেকটি দোয়া',
  'O Allah, forgive me all my sins: the small and the great, the first and the last, the open and the hidden.': 'হে আল্লাহ, আমার সব গুনাহ ক্ষমা করুন: ছোট ও বড়, আগের ও পরের, প্রকাশ্য ও গোপন।',
  'Between the two prostrations': 'দুই সিজদার মাঝে',
  'My Lord, forgive me.': 'হে আমার রব, আমাকে ক্ষমা করুন।',
  'Between the two, longer': 'দুই সিজদার মাঝে, দীর্ঘ পাঠ',
  'O Allah, forgive me, have mercy on me, give me well-being, guide me and provide for me.': 'হে আল্লাহ, আমাকে ক্ষমা করুন, আমার প্রতি রহম করুন, আমাকে সুস্থতা দিন, হিদায়াত দিন ও রিজিক দিন।',
  'Tashahhud, narrated by Ibn Mas’ud': 'তাশাহহুদ, ইবনে মাসউদ (রা.)-এর বর্ণনা',
  'All greetings are for Allah, and all prayers and good things. Peace be upon you, O Prophet, and the mercy of Allah and His blessings. Peace be upon us and upon the righteous servants of Allah. I bear witness that there is no god but Allah, and I bear witness that Muhammad is His servant and messenger.': 'সকল সম্মান, সকল নামাজ ও সকল পবিত্র বিষয় আল্লাহর জন্য। হে নবী, আপনার ওপর শান্তি, আল্লাহর রহমত ও বরকত বর্ষিত হোক। শান্তি বর্ষিত হোক আমাদের ওপর ও আল্লাহর নেক বান্দাদের ওপর। আমি সাক্ষ্য দিচ্ছি, আল্লাহ ছাড়া কোনো ইলাহ নেই, আর আমি সাক্ষ্য দিচ্ছি, মুহাম্মাদ তাঁর বান্দা ও রাসূল।',
  'Tashahhud, narrated by Ibn Abbas': 'তাশাহহুদ, ইবনে আব্বাস (রা.)-এর বর্ণনা',
  'Blessed greetings and good prayers are for Allah. Peace be upon you, O Prophet, and the mercy of Allah and His blessings. Peace be upon us and upon the righteous servants of Allah. I bear witness that there is no god but Allah, and I bear witness that Muhammad is the messenger of Allah.': 'সকল বরকতময় সম্মান ও পবিত্র নামাজ আল্লাহর জন্য। হে নবী, আপনার ওপর শান্তি, আল্লাহর রহমত ও বরকত বর্ষিত হোক। শান্তি বর্ষিত হোক আমাদের ওপর ও আল্লাহর নেক বান্দাদের ওপর। আমি সাক্ষ্য দিচ্ছি, আল্লাহ ছাড়া কোনো ইলাহ নেই, আর আমি সাক্ষ্য দিচ্ছি, মুহাম্মাদ আল্লাহর রাসূল।',
  'O Allah, send Your prayers on Muhammad and the family of Muhammad, as You sent them on Ibrahim and the family of Ibrahim. You are worthy of praise, full of glory. O Allah, bless Muhammad and the family of Muhammad, as You blessed Ibrahim and the family of Ibrahim. You are worthy of praise, full of glory.': 'হে আল্লাহ, মুহাম্মাদ ও মুহাম্মাদের পরিবারের ওপর রহমত বর্ষণ করুন, যেমন রহমত বর্ষণ করেছেন ইবরাহিম ও ইবরাহিমের পরিবারের ওপর। নিশ্চয় আপনি প্রশংসিত, মহিমান্বিত। হে আল্লাহ, মুহাম্মাদ ও মুহাম্মাদের পরিবারের ওপর বরকত দিন, যেমন বরকত দিয়েছেন ইবরাহিম ও ইবরাহিমের পরিবারের ওপর। নিশ্চয় আপনি প্রশংসিত, মহিমান্বিত।',
  'Before the salam': 'সালামের আগে',
  'O Allah, I seek refuge in You from the punishment of Hell, from the punishment of the grave, from the trials of life and death, and from the harm of the trial of the false messiah, the Dajjal.': 'হে আল্লাহ, আমি আপনার আশ্রয় চাই জাহান্নামের শাস্তি থেকে, কবরের শাস্তি থেকে, জীবন ও মৃত্যুর ফিতনা থেকে এবং মিথ্যা মসিহ দাজ্জালের ফিতনার অনিষ্ট থেকে।',
  'Before the salam, another dua': 'সালামের আগে, আরেকটি দোয়া',
  'O Allah, I have wronged myself greatly, and no one forgives sins but You. So forgive me with a forgiveness from You, and have mercy on me. You are the Forgiving, the Merciful.': 'হে আল্লাহ, আমি নিজের ওপর অনেক জুলুম করেছি, আর আপনি ছাড়া কেউ গুনাহ ক্ষমা করে না। তাই আপনার পক্ষ থেকে আমাকে ক্ষমা করুন এবং আমার প্রতি রহম করুন। আপনিই ক্ষমাশীল, দয়ালু।',
  'Salam': 'সালাম',
  'Peace be upon you, and the mercy of Allah.':
      'আপনাদের ওপর শান্তি ও আল্লাহর রহমত বর্ষিত হোক।',
  // dua-witr-and-more
  'Witr, janazah and more': 'বিতর, জানাজা ও অন্যান্য',
  'Qunut in witr': 'বিতরের কুনুত',
  'O Allah, guide me among those You have guided, give me well-being among those You have given it, take care of me among those You take care of, bless me in what You have given, and keep me from the harm of what You have decreed. You decree, and nothing is decreed over You. The one You befriend is never humbled, and the one You oppose is never honoured. Blessed are You, our Lord, and most high.': 'হে আল্লাহ, আপনি যাদের হিদায়াত দিয়েছেন তাদের মধ্যে আমাকেও হিদায়াত দিন, যাদের সুস্থতা দিয়েছেন তাদের মধ্যে আমাকেও সুস্থতা দিন, যাদের অভিভাবক হয়েছেন তাদের মধ্যে আমারও অভিভাবক হোন, আপনি যা দিয়েছেন তাতে বরকত দিন এবং আপনার ফয়সালার অনিষ্ট থেকে আমাকে রক্ষা করুন। ফয়সালা আপনিই করেন, আপনার ওপর কারও ফয়সালা চলে না। আপনি যাকে বন্ধু বানান সে কখনো অপমানিত হয় না, আর আপনি যার শত্রু সে কখনো সম্মানিত হয় না। হে আমাদের রব, আপনি বরকতময় ও সুউচ্চ।',
  'After witr': 'বিতরের পর',
  'Glory to the King, the Most Holy.': 'পরম পবিত্র বাদশাহ পবিত্র।',
  'Janazah, for the person who died': 'জানাজা, মৃত ব্যক্তির জন্য',
  'O Allah, forgive him and have mercy on him. Give him well-being and pardon him. Receive him with honour and make his entrance wide. Wash him with water, snow and hail, and cleanse him of sins as You cleanse a white garment of dirt. Give him a home better than his home, a family better than his family and a spouse better than his spouse. Let him into Paradise and protect him from the punishment of the grave, or from the punishment of the Fire.': 'হে আল্লাহ, তাকে ক্ষমা করুন ও তার প্রতি রহম করুন। তাকে নিরাপত্তা দিন ও মাফ করুন। তাকে সম্মানের সাথে গ্রহণ করুন ও তার প্রবেশস্থল প্রশস্ত করুন। তাকে পানি, বরফ ও শিলা দিয়ে ধুয়ে দিন, আর সাদা কাপড় যেমন ময়লা থেকে পরিষ্কার করেন, তেমনি তাকে গুনাহ থেকে পরিষ্কার করুন। তাকে তার ঘরের চেয়ে উত্তম ঘর, পরিবারের চেয়ে উত্তম পরিবার ও জীবনসঙ্গীর চেয়ে উত্তম জীবনসঙ্গী দিন। তাকে জান্নাতে প্রবেশ করান এবং কবরের শাস্তি থেকে, অথবা জাহান্নামের শাস্তি থেকে রক্ষা করুন।',
  'The narrator was not sure of the last words, so the text says “or”. Some words change for a woman or a group: ask your imam.': 'বর্ণনাকারী শেষের কথাগুলো নিয়ে নিশ্চিত ছিলেন না, তাই পাঠে “অথবা” আছে। নারী বা একাধিক ব্যক্তির জন্য কিছু শব্দ বদলায়: আপনার ইমামকে জিজ্ঞেস করুন।',
  'Janazah, for everyone': 'জানাজা, সবার জন্য',
  'O Allah, forgive our living and our dead, our young and our old, our men and our women, those present and those absent. O Allah, whoever of us You keep alive, keep alive in faith, and whoever of us You take, take in Islam. O Allah, do not keep his reward from us, and do not let us go astray after him.': 'হে আল্লাহ, আমাদের জীবিত ও মৃত, ছোট ও বড়, পুরুষ ও নারী, উপস্থিত ও অনুপস্থিত সবাইকে ক্ষমা করুন। হে আল্লাহ, আমাদের মধ্যে যাকে জীবিত রাখেন, তাকে ঈমানের ওপর জীবিত রাখুন, আর যাকে মৃত্যু দেন, তাকে ইসলামের ওপর মৃত্যু দিন। হে আল্লাহ, তার সওয়াব থেকে আমাদের বঞ্চিত করবেন না, আর তার পরে আমাদের পথভ্রষ্ট হতে দেবেন না।',
  'O Allah, I ask You for what is best, by Your knowledge. I ask You for strength, by Your power, and I ask You from Your great bounty. You are able and I am not. You know and I do not. You know all that is hidden. O Allah, if You know that this matter is good for me in my religion, my life and the end of my affairs, then decree it for me, make it easy for me, and bless me in it. And if You know that this matter is bad for me in my religion, my life and the end of my affairs, then turn it away from me and turn me away from it. Decree what is good for me, wherever it is, and make me content with it.': 'হে আল্লাহ, আমি আপনার জ্ঞানের মাধ্যমে আপনার কাছে কল্যাণ চাই, আপনার কুদরতের মাধ্যমে শক্তি চাই, আর আপনার মহা অনুগ্রহ থেকে চাই। আপনি পারেন, আমি পারি না। আপনি জানেন, আমি জানি না। আপনি সব গোপন বিষয় জানেন। হে আল্লাহ, আপনি যদি জানেন যে এই কাজটি আমার দ্বীন, জীবন ও পরিণামের জন্য কল্যাণকর, তবে তা আমার জন্য নির্ধারণ করুন, সহজ করুন এবং তাতে বরকত দিন। আর যদি জানেন যে এই কাজটি আমার দ্বীন, জীবন ও পরিণামের জন্য অকল্যাণকর, তবে তা আমার থেকে সরিয়ে দিন এবং আমাকেও তা থেকে সরিয়ে দিন। কল্যাণ যেখানেই থাকুক, আমার জন্য তা নির্ধারণ করুন, আর আমাকে তাতে সন্তুষ্ট করুন।',
  'Name your matter where it says “this matter”. The narrator was not sure of one phrase: it may be “now and later” in place of “my religion, my life and the end of my affairs”. The first wording is shown.': 'যেখানে “এই কাজটি” আছে সেখানে আপনার কাজের নাম নিন। বর্ণনাকারী একটি অংশে নিশ্চিত ছিলেন না: “আমার দ্বীন, জীবন ও পরিণামের জন্য”-এর জায়গায় “বর্তমান ও ভবিষ্যতের জন্য”-ও হতে পারে। এখানে প্রথম পাঠটি দেখানো হয়েছে।',
  'Prostration of recitation': 'তিলাওয়াতের সিজদা',
  'My face has prostrated to the One who created it and opened its hearing and its sight, by His might and His power.': 'আমার চেহারা সেই সত্তাকে সিজদা করল, যিনি একে সৃষ্টি করেছেন এবং নিজ শক্তি ও কুদরতে এর কান ও চোখ খুলে দিয়েছেন।',
  'Asking for rain': 'বৃষ্টি চাওয়া',
  'O Allah, give us rain that helps, that is wholesome and makes the land grow, that benefits and does not harm, soon and not late.': 'হে আল্লাহ, আমাদের এমন বৃষ্টি দিন যা উদ্ধার করে, যা সুখকর ও ফসল ফলায়, যা উপকার করে, ক্ষতি করে না, শিগগিরই, দেরিতে নয়।',
  // guide
  'Fajr': 'ফজর',
  'Two rakahs before sunrise. The Quran is recited aloud.':
      'সূর্যোদয়ের আগে দুই রাকাত। কিরাত জোরে পড়া হয়।',
  'From dawn until sunrise.': 'ভোর থেকে সূর্যোদয় পর্যন্ত।',
  '2': '২',
  'Sunnah': 'সুন্নাত',
  'Fard': 'ফরজ',
  'The Quran is recited aloud.': 'কিরাত জোরে।',
  'If you pray one rakah before sunrise, you have caught Fajr in its time.':
      'সূর্যোদয়ের আগে এক রাকাত পেলে ফজর পেয়ে গেলেন।',
  'Of all voluntary prayers, the Prophet ﷺ was most careful about the two rakahs before Fajr.':
      'এর আগের দুই রাকাত সুন্নত নবী ﷺ সবচেয়ে নিয়মিত পড়তেন।',
  'Dhuhr': 'যোহর',
  'Four rakahs after midday. The Quran is recited quietly.':
      'দুপুরের পর চার রাকাত। কিরাত আস্তে পড়া হয়।',
  'From when the sun passes its highest point until Asr begins.':
      'সূর্য সর্বোচ্চ বিন্দু পার হওয়া থেকে আসর শুরু পর্যন্ত।',
  'how many sunnah rakahs come before it': 'এর আগে সুন্নত কত রাকাত',
  '4 or 2': '৪ বা ২',
  '4': '৪',
  'The Quran is recited quietly.': 'কিরাত আস্তে।',
  'One hadith mentions four sunnah rakahs before it.':
      'এক হাদিসে এর আগে চার রাকাত সুন্নত।',
  'Another hadith mentions two before it.': 'আরেক হাদিসে আগে দুই রাকাত।',
  'On a journey the obligatory (fard) prayer is two rakahs.':
      'সফরে ফরজ দুই রাকাত।',
  'Asr': 'আসর',
  'Four rakahs in the afternoon. The Quran is recited quietly.':
      'বিকেলে চার রাকাত। কিরাত আস্তে পড়া হয়।',
  'From the end of Dhuhr until the sun turns yellow.':
      'যোহরের শেষ থেকে সূর্য হলুদ হওয়া পর্যন্ত।',
  'when Asr begins. You can choose it in Adjust times':
      'আসর কখন শুরু হয়। “সময় ঠিক করুন” পাতায় বেছে নেওয়া যায়',
  'If you wish': 'চাইলে',
  'If you pray one rakah before sunset, you have caught Asr in its time.':
      'সূর্যাস্তের আগে এক রাকাত পেলে আসর পেয়ে গেলেন।',
  'Four rakahs before it are recommended.':
      'এর আগে চার রাকাত পড়তে উৎসাহ দেওয়া হয়েছে।',
  'Three rakahs after sunset.': 'সূর্যাস্তের পর তিন রাকাত।',
  'From sunset until the light in the sky (twilight) is gone.':
      'সূর্যাস্ত থেকে গোধূলির আভা মিলিয়ে যাওয়া পর্যন্ত।',
  'which twilight ends it, the red or the white':
      'কোন আভায় এর সময় শেষ হয়, লাল না সাদা',
  '3': '৩',
  'The Prophet ﷺ was heard reciting the Quran in this prayer.':
      'এতে নবী ﷺ-কে কিরাত পড়তে শোনা গেছে।',
  'It is still three rakahs on a journey.': 'সফরেও এটি তিন রাকাত।',
  'Two sunnah rakahs after it.': 'এর পরে দুই রাকাত সুন্নত।',
  'Isha': 'এশা',
  'Four rakahs at night. Witr comes after it.': 'রাতে চার রাকাত। এরপর বিতর।',
  'It begins when the twilight is gone. The hadith mentions half of the night as its end.':
      'গোধূলির আভা মিলিয়ে গেলে শুরু। হাদিসে অর্ধেক রাতের কথা আছে।',
  'when its time ends': 'এর সময় কখন শেষ হয়',
  'odd': 'বেজোড়',
  'An odd number of rakahs, prayed last at night.':
      'বেজোড় সংখ্যক রাকাত, রাতের সবশেষে পড়া হয়।',
  'Its number is odd, and its last rakah has a dua, the qunut.':
      'এর সংখ্যা বেজোড়, আর শেষ রাকাতে একটি দুআ আছে, কুনুত।',
  'At the end of the night prayer, before Fajr.':
      'রাতের নামাজের শেষে, ফজরের আগে।',
  'whether witr is required, how three are joined, and when the qunut is said':
      'বিতর আবশ্যক কি না, তিন রাকাত কীভাবে জোড়া হবে, আর কুনুত কখন',
  '1, 3, 5 or more': '১, ৩, ৫ বা বেশি',
  'Odd': 'বেজোড়',
  'Make witr your last prayer of the night.': 'একে রাতের শেষ নামাজ করুন।',
  'One, three or five rakahs, as you wish.': 'এক, তিন বা পাঁচ রাকাত, যেমন চান।',
  'With three, recite al-A’la, al-Kafirun and al-Ikhlas.':
      'তিন রাকাত হলে আল-আ’লা, আল-কাফিরুন ও আল-ইখলাস পড়ুন।',
  'The night prayer. It is the best prayer after the obligatory ones.':
      'রাতের নামাজ। ফরজের পর এটিই সবচেয়ে উত্তম নামাজ।',
  'Like any two rakahs, prayed in pairs in the night and closed with witr.':
      'যেকোনো দুই রাকাতের মতো, রাতে জোড়ায় জোড়ায় পড়া হয়, বিতর দিয়ে শেষ।',
  'In the night. In its last third, dua is answered.':
      'রাতে। রাতের শেষ তৃতীয়াংশে দুআ কবুল হয়।',
  '2 by 2': '২ করে',
  'In pairs': 'দুই দুই করে',
  'The best prayer after the obligatory ones.': 'ফরজের পর সবচেয়ে উত্তম নামাজ।',
  'Begin with two short rakahs.': 'দুই রাকাত সংক্ষিপ্ত নামাজ দিয়ে শুরু করুন।',
  'The Prophet ﷺ prayed eleven with witr.': 'নবী ﷺ বিতরসহ এগারো রাকাত পড়তেন।',
  'The night prayer of Ramadan.': 'রমজানের রাতের নামাজ।',
  'Like any two rakahs, prayed in pairs, often in the mosque.':
      'যেকোনো দুই রাকাতের মতো, জোড়ায় জোড়ায়, অনেক সময় মসজিদে।',
  'In the nights of Ramadan.': 'রমজানের রাতে।',
  'the number of rakahs. Follow your mosque':
      'রাকাতের সংখ্যা। আপনার মসজিদকে অনুসরণ করুন',
  'Whoever prays in Ramadan with faith, hoping for reward, is forgiven his past sins.': 'যে ঈমান নিয়ে, সওয়াবের আশায় রমজানে নামাজ পড়ে, তার আগের গুনাহ মাফ হয়।',
  'The Prophet ﷺ prayed it in the mosque, and people prayed behind him.':
      'নবী ﷺ এটি মসজিদে পড়েছেন, আর মানুষ তাঁর পেছনে পড়েছে।',
  'Duha (chasht)': 'দুহা (চাশত)',
  'A morning prayer. It counts as the charity due for every joint of your body.':
      'সকালের নামাজ। শরীরের প্রতিটি জোড়ার যে সদকা পাওনা, এতে তা আদায় হয়।',
  'Like any two rakahs. Only the time is its own.':
      'যেকোনো দুই রাকাতের মতো। শুধু সময়টা আলাদা।',
  'In the morning after sunrise. It is best when the day has grown hot.':
      'সকালের পরের ভাগে। রোদ তেতে উঠলে সবচেয়ে ভালো।',
  '2, 4 or more': '২, ৪ বা বেশি',
  'Two rakahs are enough.': 'দুই রাকাতই যথেষ্ট।',
  'The Prophet ﷺ prayed four, or more.': 'নবী ﷺ চার বা তার বেশি পড়তেন।',
  'After sunrise': 'সূর্যোদয়ের পর (ইশরাক)',
  'Two rakahs for those who stay after Fajr.':
      'ফজরের পর যাঁরা বসে থাকেন তাঁদের জন্য দুই রাকাত।',
  'Like any two rakahs. You stay in your place after Fajr until the sun is up.': 'যেকোনো দুই রাকাতের মতো। ফজরের পর সূর্য ওঠা পর্যন্ত নিজের জায়গায় থাকবেন।',
  'Once the sun has risen.': 'সূর্য উঠে গেলে।',
  'Voluntary': 'নফল',
  'Pray Fajr in congregation, stay and remember Allah until the sun has risen, then pray. Hadith scholars grade this hadith differently.': 'জামাতে ফজর পড়ুন, সূর্য ওঠা পর্যন্ত বসে আল্লাহর যিকর করুন, তারপর নামাজ পড়ুন। এই হাদিসের মান নিয়ে মতভেদ আছে।',
  'Two rakahs before you sit.': 'বসার আগে দুই রাকাত।',
  'Like any two rakahs. You pray them before you sit.':
      'যেকোনো দুই রাকাতের মতো। বসার আগে পড়বেন।',
  'Whenever you enter a mosque.': 'যখনই মসজিদে ঢুকবেন।',
  'praying it at the times when voluntary prayer waits':
      'যে সময়ে নফল নামাজ পড়া হয় না, তখন এটি পড়া',
  'Pray them before sitting down.': 'বসার আগে পড়ুন।',
  'Two rakahs that follow wudu.': 'ওযুর পরের দুই রাকাত।',
  'Like any two rakahs. They follow your wudu.':
      'যেকোনো দুই রাকাতের মতো। ওযুর পরে পড়া হয়।',
  'After making wudu, day or night.': 'ওযু করার পর, দিনে বা রাতে।',
  'Pray them with your heart and your face turned to it.':
      'অন্তর ও চেহারা নামাজের দিকে ফিরিয়ে পড়ুন।',
  'Between adhan and iqamah': 'আযান ও ইকামতের মাঝে',
  'A prayer for whoever wishes.': 'যার ইচ্ছা, তার জন্য নামাজ।',
  'Like any two rakahs, for whoever wishes.':
      'যেকোনো দুই রাকাতের মতো, যে চায় তার জন্য।',
  'Between the adhan and the iqamah.': 'আযান ও ইকামতের মাঝখানে।',
  'It is for whoever wishes.': 'যে চায় তার জন্য।',
  'Jumuah': 'জুমুআ',
  'Two rakahs on Friday after the khutbah, in place of Dhuhr.':
      'শুক্রবারে খুতবার পর যোহরের বদলে দুই রাকাত।',
  'On Friday, just after midday.': 'শুক্রবার, দুপুরের ঠিক পরে।',
  'who must attend, and how many people it needs':
      'কার ওপর এটি আবশ্যক, আর কতজন লাগবে',
  'After': 'পরে',
  'It is two rakahs.': 'এটি দুই রাকাত।',
  'Take a full bath (ghusl) before it.': 'এর আগে গোসল করুন।',
  'Come early.': 'আগেভাগে আসুন।',
  'Pray as many rakahs as you can, then listen to the khutbah in silence.':
      'যতটা পারেন নামাজ পড়ুন, তারপর চুপ করে শুনুন।',
  'After it, pray four rakahs.': 'এর পরে চার রাকাত পড়ুন।',
  'Or pray two rakahs at home.': 'অথবা বাড়িতে দুই রাকাত।',
  'Eid': 'ঈদ',
  'The prayer of both Eids, with the khutbah after it.':
      'দুই ঈদের নামাজ, এরপর খুতবা।',
  'Like any two rakahs, but with extra takbirs in both.':
      'যেকোনো দুই রাকাতের মতো, তবে দুই রাকাতেই অতিরিক্ত তাকবির।',
  'On the day of both Eids. Your mosque gives the time.':
      'দুই ঈদের দিনে। সময় আপনার মসজিদ জানাবে।',
  'the number of extra takbirs. Follow your imam':
      'অতিরিক্ত তাকবিরের সংখ্যা। ইমামকে অনুসরণ করুন',
  'There is no adhan and no iqamah.': 'আযান নেই, ইকামতও নেই।',
  'The prayer comes first, then the khutbah.': 'আগে নামাজ, তারপর খুতবা।',
  'Extra takbirs are said in both rakahs.':
      'দুই রাকাতেই অতিরিক্ত তাকবির বলা হয়।',
  'Women and girls come out too.': 'নারী ও মেয়েরাও বের হন।',
  'Go by one road and come back by another.': 'এক পথে যান, অন্য পথে ফিরুন।',
  'Janazah': 'জানাজা',
  'The prayer for someone who died, in rows behind the imam.':
      'মৃত ব্যক্তির নামাজ, ইমামের পেছনে কাতার বেঁধে।',
  'It is prayed standing, with four takbirs and a dua for the person who died.':
      'দাঁড়িয়ে পড়া হয়, চার তাকবির আর মৃতের জন্য দুআসহ।',
  'When a Muslim has died.': 'কোনো মুসলিম মারা গেলে।',
  'what is said after each takbir, raising the hands, and one salam or two. Follow your imam': 'প্রতি তাকবিরের পর কী পড়া হবে, হাত তোলা, আর এক সালাম না দুই। ইমামকে অনুসরণ করুন',
  'Takbirs': 'তাকবির',
  'Stand in rows. There are four takbirs.': 'কাতারে দাঁড়ান। তাকবির চারটি।',
  'After the first, recite al-Fatiha quietly.':
      'প্রথমটির পর আস্তে আল-ফাতিহা পড়ুন।',
  'Then three more takbirs. Make dua for the person.':
      'তারপর আরও তিন তাকবির। মৃতের জন্য দুআ করুন।',
  'End with the salam.': 'সালাম দিয়ে শেষ করুন।',
  'Janazah for someone absent': 'গায়েবানা জানাজা',
  'For someone who died and is not here with you.':
      'যিনি মারা গেছেন কিন্তু এখানে উপস্থিত নেই, তাঁর জন্য।',
  'The same steps as janazah. Only the person who died is not there.':
      'জানাজার মতোই ধাপ। শুধু মৃত ব্যক্তি সামনে নেই।',
  'When the news of the death has come.': 'মৃত্যুর খবর এলে।',
  'whether this prayer is prayed, and for whom. Ask your imam':
      'এই নামাজ পড়া হবে কি না, আর কার জন্য। ইমামকে জিজ্ঞেস করুন',
  'The Prophet ﷺ prayed it for an-Najashi, the ruler of Abyssinia.':
      'নবী ﷺ আবিসিনিয়ার শাসক নাজাশির জন্য এটি পড়েছেন।',
  'Pray as for someone who is there.':
      'সামনে থাকা মৃতের জন্য যেমন, তেমনই পড়ুন।',
  'Before a decision, ask Allah to choose what is best for you.': 'কোনো সিদ্ধান্তের আগে আল্লাহর কাছে চান, আপনার জন্য যা সবচেয়ে ভালো তা যেন বেছে দেন।',
  'Like any two rakahs. The dua comes after them.':
      'যেকোনো দুই রাকাতের মতো। দুআটি এর পরে।',
  'Before you decide on something.': 'কোনো বিষয়ে সিদ্ধান্ত নেওয়ার আগে।',
  'Pray two voluntary rakahs, then say the dua.':
      'দুই রাকাত নফল পড়ুন, তারপর দুআটি পড়ুন।',
  'Name your matter in it.': 'এতে নিজের বিষয়টির নাম নিন।',
  'Repentance': 'তওবা',
  'Two rakahs to turn back to Allah after a sin.':
      'গুনাহের পর আল্লাহর দিকে ফিরে আসার দুই রাকাত।',
  'Like any two rakahs. After them, ask Allah to forgive you.':
      'যেকোনো দুই রাকাতের মতো। এরপর আল্লাহর কাছে ক্ষমা চান।',
  'After a sin.': 'গুনাহের পর।',
  'Make wudu, pray two rakahs, and ask Allah to forgive you.':
      'ওযু করুন, দুই রাকাত পড়ুন, আল্লাহর কাছে ক্ষমা চান।',
  'Eclipse': 'গ্রহণের নামাজ',
  'Two long rakahs while the sun or moon is eclipsed.':
      'সূর্য বা চন্দ্রগ্রহণ চলাকালে দীর্ঘ দুই রাকাত।',
  'Like any two rakahs, but you recite and bow twice in each, and all of it is long.': 'যেকোনো দুই রাকাতের মতো, তবে প্রতি রাকাতে কিরাত ও রুকু দুইবার, আর সবই দীর্ঘ।',
  'While the eclipse lasts.': 'যতক্ষণ গ্রহণ থাকে।',
  'bowing once or twice in each rakah': 'প্রতি রাকাতে রুকু একবার না দুইবার',
  'Long': 'দীর্ঘ',
  'Bow twice in each rakah.': 'প্রতি রাকাতে দুইবার রুকু করুন।',
  'Stand, bow and prostrate for long.': 'দাঁড়ানো, রুকু ও সিজদা দীর্ঘ করুন।',
  'Rain': 'বৃষ্টির নামাজ (ইস্তিসকা)',
  'A dua and two rakahs to ask Allah for rain.':
      'আল্লাহর কাছে বৃষ্টি চাওয়ার দোয়া ও দুই রাকাত।',
  'A dua with raised hands comes first, and the cloak is turned. The two rakahs are like any other.': 'আগে হাত তুলে দুআ, আর চাদর উল্টানো হয়। দুই রাকাত অন্য যেকোনো নামাজের মতো।',
  'When you ask Allah for rain.': 'আল্লাহর কাছে বৃষ্টি চাওয়ার সময়।',
  'the order of dua and prayer, extra takbirs, the khutbah, and praying it in congregation. Follow your imam': 'দুআ ও নামাজের ক্রম, অতিরিক্ত তাকবির, খুতবা, আর জামাতে পড়া। ইমামকে অনুসরণ করুন',
  'Aloud': 'জোরে',
  'Face the qibla, make dua and turn the cloak.':
      'কিবলামুখী হোন, দুআ করুন, চাদর উল্টান।',
  'Then two rakahs, recited aloud.': 'তারপর দুই রাকাত, কিরাত জোরে।',
  'On a journey': 'সফরে',
  'While travelling, prayers of four rakahs become two.':
      'সফরে চার রাকাতের নামাজ দুই রাকাত হয়ে যায়।',
  'Each rakah is the same as at home. Only their number changes.':
      'প্রতিটি রাকাত বাড়ির মতোই। শুধু সংখ্যা বদলায়।',
  'While you travel.': 'সফরে থাকা অবস্থায়।',
  'the distance, how many days of stay end a journey, and joining two prayers. Ask your imam before you travel': 'দূরত্ব, কত দিন থাকলে সফর শেষ হয়, আর দুই নামাজ একত্রে পড়া। সফরের আগে ইমামকে জিজ্ঞেস করুন',
  'Dhuhr, Asr, Isha': 'যোহর, আসর, ইশা',
  'Prayers of four are shortened to two.':
      'চার রাকাতের নামাজ কমে দুই রাকাত হয়।',
  'Maghrib is still three rakahs.': 'মাগরিব তিন রাকাতই থাকে।',
  'The Prophet ﷺ joined Dhuhr with Asr.':
      'নবী ﷺ যোহরের সঙ্গে আসর একত্রে পড়েছেন।',
  'And Maghrib with Isha.': 'আর মাগরিবের সঙ্গে এশা।',
  'Single prostrations': 'একক সিজদা (তিলাওয়াত ও শুকরিয়া)',
  'For a verse of sajdah, or for good news.':
      'সিজদার আয়াত পড়লে, বা কোনো সুসংবাদ পেলে।',
  'One prostration by itself, not a whole prayer.':
      'শুধু একটি সিজদা, পুরো নামাজ নয়।',
  'When you recite or hear such a verse.': 'এমন আয়াত পড়লে বা শুনলে।',
  'whether it is required, and wudu, takbir and salam for it':
      'এটি আবশ্যক কি না, আর এর জন্য ওযু, তাকবির ও সালাম',
  '1': '১',
  'Prostrate once after a verse of sajdah.':
      'সিজদার আয়াতের পর একবার সিজদা করুন।',
  'Prostrate in thanks when good news comes.':
      'ভালো খবর এলে শুকরিয়ার সিজদা করুন।',
  'Wudu': 'ওযু',
  'What you wash before prayer, in order.':
      'নামাজের আগে যা ধোবেন, ক্রমানুসারে।',
  'Before prayer, when you do not have it.': 'নামাজের আগে, ওযু না থাকলে।',
  'Wash both hands three times.': 'দুই হাত তিনবার ধুন।',
  'Rinse the mouth and the nose.': 'মুখ ও নাক পরিষ্কার করুন।',
  'Wash the face three times.': 'চেহারা তিনবার ধুন।',
  'Wash the arms to the elbows three times.': 'কনুই পর্যন্ত হাত তিনবার ধুন।',
  'Wipe the head.': 'মাথা মাসেহ করুন।',
  'Wash the feet to the ankles three times.': 'গোড়ালি পর্যন্ত পা তিনবার ধুন।',
  'Praying when ill': 'অসুস্থ অবস্থায় নামাজ',
  'How to pray sitting or lying down, when you cannot stand.':
      'দাঁড়াতে না পারলে বসে বা শুয়ে কীভাবে নামাজ পড়বেন।',
  'The words are the same. The body does what it is able to do.':
      'কথাগুলো একই। শরীর যতটা পারে ততটাই করে।',
  'When you cannot pray standing.': 'দাঁড়িয়ে নামাজ পড়তে না পারলে।',
  'how to sit or lie, praying on a chair, and how to bow and prostrate. Ask your teacher': 'কীভাবে বসা বা শোয়া, চেয়ারে নামাজ, আর রুকু-সিজদা কীভাবে। শিক্ষককে জিজ্ঞেস করুন',
  'Stand if you can. If not, sit.': 'পারলে দাঁড়ান। না পারলে বসুন।',
  'If you cannot sit, lie on your side.': 'বসতে না পারলে কাত হয়ে শুয়ে পড়ুন।',
  'Forgetting in prayer': 'নামাজে ভুল হলে (সিজদা সাহু)',
  'Two prostrations that make up for a mistake in prayer.':
      'নামাজের ভুল শোধরানোর দুটি সিজদা।',
  'Not a whole prayer. Two prostrations at the end of the one you are in.':
      'পুরো নামাজ নয়। যে নামাজে আছেন তার শেষে দুইটি সিজদা।',
  'When you added, left out or doubted something.':
      'কিছু বেশি করলে, বাদ দিলে বা সন্দেহ হলে।',
  'whether they come before the salam or after it, and which mistakes need them. Follow your imam':
      'সালামের আগে না পরে, আর কোন ভুলে লাগবে। ইমামকে অনুসরণ করুন',
  'Prostrations': 'সিজদা',
  'If you are not sure whether you prayed three rakahs or four, count the number you are sure of. Then prostrate twice before the salam.': 'তিন না চার রাকাত পড়েছেন নিশ্চিত নন: যেটুকু নিশ্চিত তা ধরে চলুন, তারপর সালামের আগে দুই সিজদা করুন।',
  'Another hadith: decide what is most likely right, finish the prayer, say the salam, then prostrate twice.': 'আরেক হাদিস: যা সঠিক মনে হয় তা ধরে পূর্ণ করুন, সালাম দিন, তারপর দুই সিজদা করুন।',
  'The Prophet ﷺ once stood up without the first sitting. He prostrated twice before the salam.': 'নবী ﷺ একবার প্রথম বৈঠক না করে দাঁড়িয়ে যান। তিনি সালামের আগে দুই সিজদা করেন।',
  'Once he prayed one rakah too many. He prostrated twice after the salam.':
      'একবার তিনি এক রাকাত বেশি পড়েন। সালামের পর দুই সিজদা করেন।',
  'Once he ended two rakahs early. He prayed them, then prostrated twice.':
      'একবার তিনি দুই রাকাত আগেই শেষ করেন। তা পড়ে নিয়ে দুই সিজদা করেন।',
  'Mistakes and missed prayers': 'কোনো কিছু ভুল হয়ে গেলে',
  'What to do if you are unsure, forget, miss a prayer or are ill.':
      'সন্দেহ হলে, ভুলে গেলে, নামাজ ছুটে গেলে বা অসুস্থ হলে কী করবেন।',
  'If you missed a prayer because you slept or forgot, pray it as soon as you remember.':
      'ঘুমে বা ভুলে ছুটে গেলে: মনে পড়লেই পড়ে নিন।',
  'If you forgot the first sitting and are already standing straight, carry on.':
      'প্রথম বৈঠক ভুলে গিয়ে সোজা দাঁড়িয়ে গেছেন: চালিয়ে যান।',
  'Then prostrate twice at the end.': 'তারপর শেষে দুই সিজদা করুন।',
  'If you cannot stand, pray sitting. If you cannot sit, pray lying on your side.':
      'দাঁড়াতে না পারলে বসুন। বসতে না পারলে কাত হয়ে শুয়ে পড়ুন।',
  'During a period there is no prayer, and none to make up.':
      'হায়েজের সময় নামাজ নেই, পরে পড়ে দিতেও হয় না।',
  'Times without voluntary prayer': 'যে সময়ে নামাজ অপেক্ষা করে',
  'Times of the day when voluntary prayers are not prayed.':
      'দিনের যেসব সময়ে নফল নামাজ পড়া হয় না।',
  'While the sun rises, at its highest point, and while it sets.':
      'সূর্য ওঠার সময়, ঠিক মাঝ আকাশে থাকার সময়, আর ডোবার সময়।',
  'prayers that have a cause, such as entering the mosque':
      'যে নামাজের কারণ আছে, যেমন মসজিদে ঢোকা',
  'Also after Fajr until sunrise.': 'ফজরের পর সূর্যোদয় পর্যন্তও।',
  'And after Asr until sunset.': 'আর আসরের পর সূর্যাস্ত পর্যন্ত।',
  // step
  'Before you start': 'শুরু করার আগে',
  'Make wudu, face the qibla (the direction of the Kaaba), and intend in your heart the prayer you are about to pray.':
      'ওযু করুন, কিবলামুখী হোন, আর কোন নামাজ পড়ছেন তা মনে মনে জানুন।',
  'Takbir': 'তাকবির',
  'Stand. Raise both hands to the shoulders or the ears and say Allahu akbar.':
      'দাঁড়ান। দুই হাত কাঁধ বা কান পর্যন্ত তুলে আল্লাহু আকবার বলুন।',
  'Opening dua': 'শুরুর দুআ (সানা)',
  'Put the right hand over the left. Say one of these quietly.':
      'ডান হাত বাম হাতের ওপর রাখুন। এর একটি আস্তে পড়ুন।',
  'where the hands rest': 'হাত কোথায় থাকবে',
  'Recite al-Fatiha, then Amin. Then recite another surah.':
      'আল-ফাতিহা পড়ুন, তারপর আমিন। তারপর আরেকটি সূরা পড়ুন।',
  'Bismillah and Amin aloud, and reciting behind an imam':
      'বিসমিল্লাহ ও আমিন জোরে বলা, আর ইমামের পেছনে পড়া',
  'Say Allahu akbar and bow. Put your hands on your knees, keep your back straight, and stay until your body is still.': 'আল্লাহু আকবার বলে রুকু করুন। হাত হাঁটুতে, পিঠ সোজা, স্থির হওয়া পর্যন্ত।',
  'raising the hands before and after bowing': 'রুকুর আগে ও পরে হাত তোলা',
  'Standing up': 'রুকু থেকে ওঠা',
  'Say the first words as you rise from bowing. When you are standing straight, say the words of praise.':
      'উঠতে উঠতে প্রথম কথাটি বলুন। সোজা হয়ে দাঁড়িয়ে প্রশংসার কথাটি বলুন।',
  'Say Allahu akbar and go down on seven parts: forehead with nose, both hands, both knees and the toes of both feet. Keep the forearms off the ground. You are closest to your Lord here, so make dua.': 'আল্লাহু আকবার বলে সাত অঙ্গে সিজদা করুন: নাকসহ কপাল, দুই হাত, দুই হাঁটু আর দুই পায়ের আঙুল। কনুই পর্যন্ত হাত মাটি থেকে তুলে রাখুন। এখানে আপনি রবের সবচেয়ে কাছে, তাই দুআ করুন।',
  'Sitting between': 'দুই সিজদার মাঝে বসা',
  'Say Allahu akbar, sit up, and stay sitting until your body is still.':
      'আল্লাহু আকবার বলে উঠে বসুন, স্থির হওয়া পর্যন্ত।',
  'how to sit': 'কীভাবে বসতে হবে',
  'Prostrate again': 'আবার সিজদা',
  'Prostrate a second time, in the same way. This completes one rakah.':
      'আগের মতোই। এতে এক রাকাত পূর্ণ হয়।',
  'Second rakah': 'দ্বিতীয় রাকাত',
  'Stand up and do the same again, from al-Fatiha with another surah to the second prostration.': 'দাঁড়িয়ে আবার একই রকম করুন, আল-ফাতিহা ও আরেকটি সূরা থেকে দ্বিতীয় সিজদা পর্যন্ত।',
  'Last sitting': 'শেষ বৈঠক',
  'Sit and say the tashahhud, then salawat on the Prophet ﷺ. Then ask Allah for protection and make dua.':
      'বসে তাশাহহুদ, তারপর দরুদ পড়ুন, তারপর আশ্রয় চান ও দুআ করুন।',
  'which tashahhud is said, and how to sit':
      'কোন তাশাহহুদ পড়া হবে, আর কীভাবে বসতে হবে',
  'Turn your face to the right and say it, then to the left.':
      'ডান দিকে মুখ ফিরিয়ে বলুন, তারপর বাম দিকে।',
  'First sitting': 'প্রথম বৈঠক',
  'After two rakahs, sit and say the tashahhud. Then stand up.':
      'দুই রাকাতের পর বসে তাশাহহুদ পড়ুন। তারপর দাঁড়ান।',
  'which of the two is said, and how to sit':
      'দুইটির কোনটি পড়া হবে, আর কীভাবে বসতে হবে',
  'Third and fourth rakah': 'তৃতীয় ও চতুর্থ রাকাত',
  'Recite only al-Fatiha. The rest is the same as before.':
      'শুধু আল-ফাতিহা পড়ুন। বাকিটা আগের মতোই।',
  'Third rakah': 'তৃতীয় রাকাত',
  'Choose an odd number': 'বেজোড় সংখ্যা বেছে নিন',
  'Pray one, three or five rakahs. This walk is for one or three.': 'এক, তিন বা পাঁচ রাকাত পড়ুন। এখানে এক বা তিন রাকাতের নিয়ম দেখানো হয়েছে।',
  'With three, first pray two': 'তিন রাকাত হলে আগে দুই রাকাত পড়ুন',
  'Recite al-A’la after al-Fatiha in the first, and al-Kafirun in the second. With one rakah, begin with the takbir and go on to the next step.': 'প্রথম রাকাতে আল-ফাতিহার পর আল-আ’লা, দ্বিতীয়টিতে আল-কাফিরুন পড়ুন। এক রাকাত হলে তাকবির দিয়ে শুরু করে পরের ধাপে যান।',
  'whether all three are joined, or the two end with a salam and one follows':
      'তিন রাকাত একসঙ্গে, নাকি দুই রাকাতে সালাম দিয়ে পরে এক রাকাত',
  'The last rakah': 'শেষ রাকাত',
  'Recite al-Fatiha. With three, recite al-Ikhlas after it.':
      'আল-ফাতিহা পড়ুন। তিন রাকাত হলে এরপর আল-ইখলাস পড়ুন।',
  'Qunut': 'কুনুত',
  'Say this dua. One hadith has it before bowing.':
      'এই দুআ পড়ুন। একটি হাদিসে এটি রুকুর আগে।',
  'saying it before or after bowing, its words, raising the hands for it, and whether it is said all year':
      'রুকুর আগে না পরে, কোন দুআ, হাত তোলা, আর সারা বছর পড়া হবে কি না',
  'After the salam': 'সালামের পর',
  'Say this three times, and draw out the last one.':
      'এটি তিনবার বলুন, শেষবার টেনে।',
  'Rise in the night': 'রাতে উঠুন',
  'Begin with two short rakahs. The last third of the night is the best time for dua.': 'দুই রাকাত সংক্ষিপ্ত নামাজ দিয়ে শুরু করুন। দুআর সবচেয়ে ভালো সময় রাতের শেষ তৃতীয়াংশ।',
  'Go on two by two': 'দুই দুই করে পড়তে থাকুন',
  'Pray as many pairs as you can. The Prophet ﷺ prayed eleven rakahs, with witr in them.':
      'যত জোড়া পারেন পড়ুন। নবী ﷺ বিতরসহ এগারো রাকাত পড়তেন।',
  'Close with witr': 'বিতর দিয়ে শেষ করুন',
  'Make witr the last prayer of your night.': 'বিতরকে রাতের শেষ নামাজ করুন।',
  'The night prayer goes in pairs. Follow your imam until he ends.':
      'রাতের নামাজ জোড়ায় জোড়ায়। ইমাম শেষ করা পর্যন্ত তাঁর সঙ্গে পড়ুন।',
  'the number of rakahs': 'রাকাতের সংখ্যা',
  'More, if you wish': 'চাইলে আরও',
  'Two rakahs are enough. The Prophet ﷺ prayed four, or more.':
      'দুই রাকাতই যথেষ্ট। নবী ﷺ চার বা তার বেশি পড়তেন।',
  'Stay after Fajr': 'ফজরের পর বসে থাকুন',
  'Pray Fajr in congregation, then sit and remember Allah until the sun has risen.':
      'জামাতে ফজর পড়ুন, তারপর সূর্য ওঠা পর্যন্ত বসে আল্লাহর যিকর করুন।',
  'Say this dua. Then pray before you sit down.':
      'এই দুআ পড়ুন। তারপর বসার আগে নামাজ পড়ুন।',
  'Finish your wudu': 'ওযু শেষ করুন',
  'Say these words. Then pray with your heart and your face turned to it.':
      'এই কথাগুলো বলুন। তারপর অন্তর ও চেহারা নামাজের দিকে ফিরিয়ে নামাজ পড়ুন।',
  'There is a prayer before the iqamah, for whoever wishes. The hadith gives no number. This walk has two rakahs.': 'যে চায়, তার জন্য ইকামতের আগে একটি নামাজ আছে। হাদিসে কোনো সংখ্যা নেই। এখানে দুই রাকাত দেখানো হয়েছে।',
  'Make wudu and face the qibla. There is no adhan and no iqamah.':
      'ওযু করে কিবলামুখী হোন। আযান নেই, ইকামতও নেই।',
  'Extra takbirs': 'অতিরিক্ত তাকবির',
  'Before reciting, say the extra takbirs with your imam. One hadith has seven here.':
      'কিরাতের আগে ইমামের সঙ্গে অতিরিক্ত তাকবির বলুন। একটি হাদিসে এখানে সাতটি।',
  'the number of these takbirs, and whether they come before the recitation in the second rakah. Follow your imam': 'এই তাকবিরের সংখ্যা, আর দ্বিতীয় রাকাতে তা কিরাতের আগে কি না। ইমামকে অনুসরণ করুন',
  'Recite al-Fatiha, then Amin. Then another surah: the Prophet ﷺ recited Qaf, or al-A’la.': 'আল-ফাতিহা পড়ুন, তারপর আমিন। তারপর আরেকটি সূরা: নবী ﷺ ক্বাফ বা আল-আ’লা পড়তেন।',
  'Extra takbirs again': 'আবার অতিরিক্ত তাকবির',
  'Stand up for the second rakah and say the extra takbirs with your imam. The same hadith has five here, before reciting.': 'দ্বিতীয় রাকাতে দাঁড়িয়ে ইমামের সঙ্গে অতিরিক্ত তাকবির বলুন। একই হাদিসে এখানে পাঁচটি, কিরাতের আগে।',
  'Al-Fatiha again': 'আবার আল-ফাতিহা',
  'Recite al-Fatiha, then another surah: the Prophet ﷺ recited al-Qamar, or al-Ghashiyah.': 'আল-ফাতিহা পড়ুন, তারপর আরেকটি সূরা: নবী ﷺ আল-কামার বা আল-গাশিয়াহ পড়তেন।',
  'The rest of the rakah': 'রাকাতের বাকি অংশ',
  'Bow, stand up straight, prostrate, sit and prostrate again, as in the first rakah.': 'প্রথম রাকাতের মতো রুকু করুন, সোজা হয়ে দাঁড়ান, সিজদা করুন, বসুন, আবার সিজদা করুন।',
  'The khutbah': 'খুতবা',
  'Stay seated and listen. It comes after the prayer.':
      'বসে থেকে শুনুন। এটি নামাজের পরে হয়।',
  'Stand in rows': 'কাতারে দাঁড়ান',
  'Make wudu, face the qibla and stand in rows behind the imam. He stands by the head of a man, and by the middle of a woman.': 'ওযু করে কিবলামুখী হয়ে ইমামের পেছনে কাতারে দাঁড়ান। ইমাম পুরুষের মাথা বরাবর আর নারীর মাঝ বরাবর দাঁড়ান।',
  'First takbir': 'প্রথম তাকবির',
  'Raise your hands and say Allahu akbar. Put the right hand over the left.':
      'হাত তুলে আল্লাহু আকবার বলুন। ডান হাত বাম হাতের ওপর রাখুন।',
  'Recite it quietly.': 'এটি আস্তে পড়ুন।',
  'al-Fatiha or the opening praise here': 'এখানে আল-ফাতিহা, নাকি সানা',
  'Three more takbirs': 'আরও তিন তাকবির',
  'Say Allahu akbar three more times. With them come the salawat on the Prophet ﷺ and a sincere dua for the person who died.': 'আরও তিনবার আল্লাহু আকবার বলুন। এর সঙ্গে আছে নবী ﷺ-এর ওপর দরুদ আর মৃতের জন্য আন্তরিক দুআ।',
  'what is said after which takbir, and raising the hands. Follow your imam':
      'কোন তাকবিরের পর কী পড়া হবে, আর হাত তোলা। ইমামকে অনুসরণ করুন',
  'A short pause': 'একটু থামা',
  'After the fourth takbir, pause for a moment.':
      'চতুর্থ তাকবিরের পর একটু অপেক্ষা করুন।',
  'one salam or two. Follow your imam':
      'এক সালাম না দুই সালাম। ইমামকে অনুসরণ করুন',
  'Make wudu, face the qibla and stand in rows behind the imam, as for someone who is there.': 'ওযু করে কিবলামুখী হয়ে ইমামের পেছনে কাতারে দাঁড়ান, যেমন সামনে থাকা মৃতের জন্য দাঁড়ানো হয়।',
  'The dua': 'দুআ',
  'Say it after the prayer, and name your matter where it says “this matter”.': 'নামাজের পর এটি পড়ুন, আর যেখানে “এই বিষয়” আছে সেখানে নিজের বিষয়টির নাম নিন।',
  'Ask for forgiveness': 'ক্ষমা চান',
  'Ask Allah to forgive you.': 'আল্লাহর কাছে ক্ষমা চান।',
  'Make wudu and face the qibla. It is prayed together, with the call “Prayer in congregation”.': 'ওযু করে কিবলামুখী হোন। এটি জামাতে পড়া হয়, ডাক দেওয়া হয় “জামাতে নামাজ” বলে।',
  'A long recitation': 'দীর্ঘ কিরাত',
  'Recite al-Fatiha, then recite the Quran for a long time.':
      'আল-ফাতিহা পড়ুন, তারপর দীর্ঘ সময় কুরআন পড়ুন।',
  'reciting it aloud or quietly': 'জোরে না আস্তে পড়া',
  'A long bowing': 'দীর্ঘ রুকু',
  'Say Allahu akbar and bow for a long time.':
      'আল্লাহু আকবার বলে দীর্ঘ সময় রুকু করুন।',
  'Stand and recite again': 'দাঁড়িয়ে আবার কিরাত',
  'Say these words as you rise. Do not prostrate yet. Recite again, shorter than before.': 'উঠতে উঠতে এই কথা বলুন। এখনই সিজদা করবেন না। আবার কিরাত পড়ুন, আগের চেয়ে ছোট।',
  'Bow a second time': 'দ্বিতীয়বার রুকু',
  'Say Allahu akbar and bow again, shorter than the first time.':
      'আল্লাহু আকবার বলে আবার রুকু করুন, প্রথমটির চেয়ে ছোট।',
  'Do the same again: recite, bow, recite, bow, then prostrate twice. Each standing and bowing is shorter than before.': 'আবার একই রকম করুন: কিরাত, রুকু, কিরাত, রুকু, তারপর দুই সিজদা। প্রতিটি দাঁড়ানো ও রুকু আগেরটির চেয়ে ছোট।',
  'After the prayer': 'নামাজের পর',
  'Remember Allah, make dua and ask Him for forgiveness.':
      'আল্লাহকে স্মরণ করুন, দুআ করুন, তাঁর কাছে ক্ষমা চান।',
  'Go out humbly': 'বিনয়ের সঙ্গে বের হোন',
  'Make wudu. Go to the place of prayer in simple clothes, humble before Allah.':
      'ওযু করুন। সাধারণ কাপড়ে, আল্লাহর সামনে বিনীত হয়ে নামাজের জায়গায় যান।',
  'Ask for rain': 'বৃষ্টি চান',
  'Face the qibla, raise the hands high and ask Allah for rain.':
      'কিবলামুখী হয়ে হাত উঁচু করে তুলে আল্লাহর কাছে বৃষ্টি চান।',
  'whether this dua comes before the prayer or after it':
      'এই দুআ নামাজের আগে না পরে',
  'Turn the cloak': 'চাদর উল্টানো',
  'Put the right side of the cloak on the left.':
      'চাদরের ডান পাশ বাম দিকে দিন।',
  'Then two rakahs': 'তারপর দুই রাকাত',
  'There is no adhan and no iqamah. The recitation is aloud.':
      'আযান নেই, ইকামতও নেই। কিরাত জোরে।',
  'extra takbirs as in Eid, the khutbah, and praying it in congregation. Follow your imam':
      'ঈদের মতো অতিরিক্ত তাকবির, খুতবা, আর জামাতে পড়া। ইমামকে অনুসরণ করুন',
  'Make wudu, face the qibla, and know in your heart which prayer you pray. Dhuhr, Asr and Isha have two rakahs on a journey.': 'ওযু করুন, কিবলামুখী হোন, আর কোন নামাজ পড়ছেন তা মনে মনে জানুন। সফরে যোহর, আসর ও এশা দুই রাকাত।',
  'the distance, and how many days of stay end a journey. Ask your imam before you travel':
      'দূরত্ব, আর কত দিন থাকলে সফর শেষ হয়। সফরের আগে ইমামকে জিজ্ঞেস করুন',
  'Joining two prayers': 'দুই নামাজ একত্রে পড়া',
  'On a journey the Prophet ﷺ joined Dhuhr with Asr, and Maghrib with Isha. Maghrib stays three rakahs.': 'সফরে নবী ﷺ যোহরের সঙ্গে আসর আর মাগরিবের সঙ্গে এশা একত্রে পড়েছেন। মাগরিব তিন রাকাতই থাকে।',
  'joining two prayers on a journey': 'সফরে দুই নামাজ একত্রে পড়া',
  'After a verse of sajdah': 'সিজদার আয়াতের পর',
  'Prostrate when you recite such a verse, or hear it recited.':
      'এমন আয়াত পড়লে বা শুনলে সিজদা করুন।',
  'whether it is required': 'এটি আবশ্যক কি না',
  'Prostrate once': 'একবার সিজদা',
  'Go down once on seven parts, as in the prayer: forehead with nose, both hands, both knees and the toes of both feet.': 'নামাজের মতো সাত অঙ্গে একবার সিজদা করুন: নাকসহ কপাল, দুই হাত, দুই হাঁটু আর দুই পায়ের আঙুল।',
  'wudu, the takbir and the salam for it': 'এর জন্য ওযু, তাকবির ও সালাম',
  'In thanks': 'শুকরিয়ায়',
  'When good news comes, prostrate to Allah in thanks.':
      'ভালো খবর এলে আল্লাহর শুকরিয়ায় সিজদা করুন।',
  'Stand, if you can': 'পারলে দাঁড়ান',
  'Pray standing as always. If you cannot, there is an easier way.':
      'সব সময়ের মতো দাঁড়িয়ে পড়ুন। না পারলে সহজ পথ আছে।',
  'Sit, if you cannot stand': 'দাঁড়াতে না পারলে বসুন',
  'Pray sitting, and say the same words. The Prophet ﷺ was seen praying cross-legged.': 'বসে নামাজ পড়ুন, কথাগুলো একই। নবী ﷺ-কে চারজানু হয়ে বসে নামাজ পড়তে দেখা গেছে।',
  'how to sit, and praying on a chair': 'কীভাবে বসতে হবে, আর চেয়ারে নামাজ',
  'Bend as far as you can': 'যতটা পারেন ঝুঁকুন',
  'If you cannot bow or prostrate, bend forward, and lower for the prostration than for the bowing. The Prophet ﷺ did so when he prayed on his mount.': 'রুকু বা সিজদা করতে না পারলে সামনে ঝুঁকুন, সিজদার জন্য রুকুর চেয়ে বেশি। নবী ﷺ বাহনের ওপর নামাজে এমন করেছেন।',
  'how someone who is ill bows and prostrates. Ask your teacher':
      'অসুস্থ ব্যক্তি কীভাবে রুকু ও সিজদা করবেন। শিক্ষককে জিজ্ঞেস করুন',
  'Lie on your side': 'কাত হয়ে শুয়ে পড়ুন',
  'If you cannot sit either, pray lying on your side.':
      'বসতেও না পারলে কাত হয়ে শুয়ে নামাজ পড়ুন।',
  'how to lie, and how to move for bowing and prostration':
      'কীভাবে শুতে হবে, আর রুকু ও সিজদার জন্য কীভাবে নড়তে হবে',
  'Finish the prayer first': 'আগে নামাজ পূর্ণ করুন',
  'Pray the rakahs that are still missing. Stay seated after the last tashahhud, and do not say the salam yet.': 'যে রাকাত বাকি আছে তা পড়ুন। শেষ তাশাহহুদের পর বসে থাকুন, এখনই সালাম দেবেন না।',
  'whether the two prostrations come before the salam or after it. Follow your imam':
      'দুই সিজদা সালামের আগে না পরে। ইমামকে অনুসরণ করুন',
  'First prostration': 'প্রথম সিজদা',
  'Say Allahu akbar and prostrate.': 'আল্লাহু আকবার বলে সিজদা করুন।',
  'Sit up': 'উঠে বসুন',
  'Sit until you are calm.': 'স্থির হওয়া পর্যন্ত বসুন।',
  'Second prostration': 'দ্বিতীয় সিজদা',
  'Say Allahu akbar and prostrate again.': 'আল্লাহু আকবার বলে আবার সিজদা করুন।',
  'Sit up and end with the salam.': 'উঠে বসে সালাম দিয়ে শেষ করুন।',
  'whether the tashahhud is said again before it':
      'এর আগে আবার তাশাহহুদ পড়া হবে কি না',
  // way
  'Raising the hands': 'হাত তোলা',
  'Only at the opening': 'শুধু শুরুতে',
  'Tirmidhi 257, Abu Dawud 748. Graders differ':
      'তিরমিযি ২৫৭, আবু দাউদ ৭৪৮। মান নিয়ে মতভেদ আছে',
  'Also before and after bowing': 'রুকুর আগে ও পরেও',
  'Bukhari 735, 736': 'বুখারি ৭৩৫, ৭৩৬',
  'At bowing, and on standing for the third rakah':
      'রুকুতে, আর তৃতীয় রাকাতে দাঁড়ানোর সময়ও',
  'Bukhari 739': 'বুখারি ৭৩৯',
  'How high the hands go': 'হাত কতটা উঠবে',
  'To the shoulders': 'কাঁধ পর্যন্ত',
  'Bukhari 735': 'বুখারি ৭৩৫',
  'To the ears': 'কান পর্যন্ত',
  'Muslim 391': 'মুসলিম ৩৯১',
  'Hands while standing': 'দাঁড়ানো অবস্থায় হাত',
  'Below the navel': 'নাভির নিচে',
  'Abu Dawud 756, 758. Graded weak': 'আবু দাউদ ৭৫৬, ৭৫৮। যঈফ বলা হয়েছে',
  'Above the navel': 'নাভির ওপরে',
  'Abu Dawud 757. Graders differ': 'আবু দাউদ ৭৫৭। মান নিয়ে মতভেদ আছে',
  'On the chest': 'বুকের ওপর',
  'Abu Dawud 759, told by Tawus, who did not meet the Prophet ﷺ':
      'আবু দাউদ ৭৫৯, তাউস থেকে বর্ণিত, যিনি নবী ﷺ-এর সাক্ষাৎ পাননি',
  'At the sides': 'দুই পাশে ঝোলানো',
  'A reviewer still has to give its source':
      'একজন পর্যালোচকের এখনো এর সূত্র দেওয়া বাকি',
  'Sitting': 'বসা',
  'Always on the left foot': 'সব সময় বাম পায়ের ওপর',
  'Bukhari 827, Muslim 498': 'বুখারি ৮২৭, মুসলিম ৪৯৮',
  'On the left hip in the last sitting, when the prayer has two sittings':
      'নামাজে দুই বৈঠক থাকলে শেষ বৈঠকে বাম নিতম্বের ওপর',
  'Bukhari 828, Abu Dawud 963': 'বুখারি ৮২৮, আবু দাউদ ৯৬৩',
  'On the left hip in every last sitting': 'প্রতিটি শেষ বৈঠকে বাম নিতম্বের ওপর',
  'Bukhari 828': 'বুখারি ৮২৮',
  'Always on the left hip': 'সব সময় বাম নিতম্বের ওপর',
  'The finger in the tashahhud': 'তাশাহহুদে আঙুল',
  'Up at “la ilaha”, down at “illa Allah”':
      '“লা ইলাহা”-তে ওঠে, “ইল্লাল্লাহ”-তে নামে',
  'Up at “illa Allah”, and it stays up': '“ইল্লাল্লাহ”-তে ওঠে, উঠেই থাকে',
  '“He did not move it”: Abu Dawud 989, graded weak':
      '“তিনি তা নাড়াতেন না”: আবু দাউদ ৯৮৯, যঈফ বলা হয়েছে',
  'Points at each “Allah”': 'প্রতিটি “আল্লাহ” শব্দে ইশারা',
  'Moves left and right, all through': 'পুরো সময় ডানে-বামে নড়ে',
  '“I saw him moving it”: Nasa’i 889':
      '“আমি তাঁকে তা নাড়াতে দেখেছি”: নাসাঈ ৮৮৯',
  // city
  'London': 'লন্ডন',
  'United Kingdom': 'যুক্তরাজ্য',
  'New York': 'নিউ ইয়র্ক',
  'United States': 'যুক্তরাষ্ট্র',
  'Istanbul': 'ইস্তাম্বুল',
  'Türkiye': 'তুরস্ক',
  'Dhaka': 'ঢাকা',
  'Bangladesh': 'বাংলাদেশ',
  'Kuala Lumpur': 'কুয়ালালামপুর',
  'Malaysia': 'মালয়েশিয়া',
  'Cape Town': 'কেপ টাউন',
  'South Africa': 'দক্ষিণ আফ্রিকা',
  // groups of the prayer pages
  'The five prayers': 'পাঁচ ওয়াক্ত নামাজ',
  'Night and day': 'রাত ও দিন',
  'Friday and Eid': 'জুমা ও ঈদ',
  'Learn': 'শিখুন',
  // the pictures of a prayer
  'standing straight, arms at the sides': 'সোজা হয়ে দাঁড়ানো, হাত দুই পাশে',
  'standing, right hand over the left below the navel':
      'দাঁড়ানো, নাভির নিচে বাম হাতের ওপর ডান হাত',
  'standing, right hand over the left above the navel':
      'দাঁড়ানো, নাভির ওপরে বাম হাতের ওপর ডান হাত',
  'standing, right hand over the left on the chest':
      'দাঁড়ানো, বুকে বাম হাতের ওপর ডান হাত',
  'hands raised to the shoulders': 'দুই হাত কাঁধ পর্যন্ত তোলা',
  'hands raised to the ears': 'দুই হাত কান পর্যন্ত তোলা',
  'standing with the hands raised high in dua':
      'দাঁড়িয়ে দুই হাত অনেক উঁচু করে দোয়া',
  'bowing, hands on the knees, back straight': 'রুকু, হাত হাঁটুতে, পিঠ সোজা',
  'prostrating, with the forehead, hands, knees and toes on the ground and the elbows up':
      'সিজদা, কপাল, হাত, হাঁটু ও পায়ের আঙুল মাটিতে, কনুই উঁচু',
  'sitting on the left foot': 'বাম পায়ের ওপর বসা',
  'sitting on the left hip': 'বাম নিতম্বের ওপর বসা',
  'sitting and bending forward': 'বসে সামনে ঝুঁকা',
  'sitting and bending forward, lower than before': 'বসে আগের চেয়ে বেশি ঝুঁকা',
  'lying on the side': 'কাত হয়ে শোয়া',
  'The feet from behind. The left foot comes out to the right, the right foot stands upright, and the person sits on the ground':
      'পেছন থেকে দুই পা। বাম পা ডান দিকে বের করা, ডান পা খাড়া, আর মাটিতে বসা',
  'The feet from behind. The left foot lies flat with the person sitting on it, and the right foot stands upright':
      'পেছন থেকে দুই পা। বাম পা বিছিয়ে তার ওপর বসা, ডান পা খাড়া',
  'The head from above, turning right, then left':
      'ওপর থেকে মাথা, আগে ডানে, তারপর বামে ফেরানো',
  'Raising the hands here is left open. Ask your teacher.':
      'এখানে হাত তোলা হবে কি না তা খোলা রাখা হলো। আপনার শিক্ষককে জিজ্ঞেস করুন।',
  'The hands are shown in one of four places.':
      'হাত রাখার চারটি জায়গার একটি দেখানো হলো।',
  'Hands raised': 'হাত তোলা',
  'Hands not raised here': 'এখানে হাত তোলা হয় না',
  'Not raised here': 'এখানে তোলা হয় না',
  'On the left hip': 'বাম নিতম্বের ওপর',
  'On the left foot': 'বাম পায়ের ওপর',
  'Body': 'শরীর',
  'Feet': 'পা',
  'Right hand': 'ডান হাত',
  'One way to sit here. Ask your teacher for yours.':
      'এখানে বসার একটি ধরন দেখানো হলো। আপনার ধরনটি শিক্ষকের কাছে জেনে নিন।',
  'The head, from above': 'ওপর থেকে মাথা',
  'The tip shows where the face points': 'ছুঁচালো অংশটি দেখায় মুখ কোন দিকে',
  'One way to sit. Sit as you are able.':
      'বসার একটি ধরন। আপনি যেভাবে পারেন বসুন।',
  'How to lie is left open. Ask your teacher.':
      'কীভাবে শোবেন তা খোলা রাখা হলো। আপনার শিক্ষককে জিজ্ঞেস করুন।',
  'Al-Ikhlas': 'আল-ইখলাস',
  'Al-Falaq': 'আল-ফালাক',
  'An-Nas': 'আন-নাস',
  // words for the amols
  'Beginning the night prayer': 'রাতের নামাজের শুরুতে',
  'When you stand for prayer in the night': 'রাতে নামাজে দাঁড়ালে',
  'O Allah, Lord of Jibril, Mikail and Israfil, Creator of the heavens and the earth, Knower of the unseen and the seen: You judge between Your servants in what they differed about. Guide me, by Your leave, to the truth in what people differ about. You guide whom You will to a straight path.': 'হে আল্লাহ, জিবরাঈল, মিকাঈল ও ইসরাফিলের রব, আসমান ও জমিনের স্রষ্টা, অদৃশ্য ও দৃশ্যের জ্ঞানী: আপনার বান্দারা যে বিষয়ে মতভেদ করত, আপনিই তার ফয়সালা করেন। সত্যের যে বিষয়ে মতভেদ হয়েছে, আপনার অনুমতিতে আমাকে তাতে পথ দেখান। আপনি যাকে চান সরল পথ দেখান।',
  'Beginning the night prayer, a longer dua':
      'রাতের নামাজের শুরুতে, দীর্ঘ দোয়া',
  'O Allah, praise is Yours: You sustain the heavens and the earth and all who are in them. Praise is Yours: Yours is the kingdom of the heavens and the earth and all who are in them. Praise is Yours: You are the light of the heavens and the earth. Praise is Yours: You are the Truth, Your promise is true, the meeting with You is true, Your word is true, Paradise is true, the Fire is true, the prophets are true, Muhammad ﷺ is true, and the Hour is true. O Allah, to You I have submitted, in You I believe, on You I rely, to You I turn, by You I argue, and to You I bring my case. So forgive me what I did before and what I will do later, what I hid and what I showed. You bring forward and You put back. There is no god but You.': 'হে আল্লাহ, সব প্রশংসা আপনার: আপনি আসমান, জমিন ও এদের মধ্যে যারা আছে সবার ধারক। সব প্রশংসা আপনার: আসমান, জমিন ও এদের মধ্যে যারা আছে সবার রাজত্ব আপনার। সব প্রশংসা আপনার: আপনি আসমান ও জমিনের নূর। সব প্রশংসা আপনার: আপনি সত্য, আপনার ওয়াদা সত্য, আপনার সাক্ষাৎ সত্য, আপনার কথা সত্য, জান্নাত সত্য, জাহান্নাম সত্য, নবীগণ সত্য, মুহাম্মাদ ﷺ সত্য, কিয়ামত সত্য। হে আল্লাহ, আমি আপনার কাছেই আত্মসমর্পণ করেছি, আপনার ওপর ঈমান এনেছি, আপনার ওপর ভরসা করেছি, আপনার দিকে ফিরেছি, আপনার সাহায্যেই বিতর্ক করি এবং আপনার কাছেই বিচার চাই। তাই আমার আগের ও পরের, গোপন ও প্রকাশ্য সব গুনাহ মাফ করুন। আপনিই এগিয়ে দেন, আপনিই পিছিয়ে দেন। আপনি ছাড়া কোনো ইলাহ নেই।',
  'At the end of witr': 'বিতরের শেষে',
  'O Allah, I seek refuge in Your pleasure from Your anger, and in Your pardon from Your punishment, and I seek refuge in You from You. I cannot count Your praises. You are as You have praised Yourself.': 'হে আল্লাহ, আমি আপনার সন্তুষ্টির মাধ্যমে আপনার অসন্তুষ্টি থেকে, আপনার ক্ষমার মাধ্যমে আপনার শাস্তি থেকে আশ্রয় চাই, আর আপনার কাছেই আপনার থেকে আশ্রয় চাই। আপনার প্রশংসা গুনে শেষ করতে পারি না। আপনি তেমনই, যেমন আপনি নিজের প্রশংসা করেছেন।',
  'In prostration at night': 'রাতে সিজদায়',
  'After wudu, a longer wording': 'ওযুর পরে, আরেকটু দীর্ঘ',
  'I bear witness that there is no god but Allah, alone, without partner, and I bear witness that Muhammad is His servant and messenger. O Allah, make me one of those who repent, and make me one of those who purify themselves.': 'আমি সাক্ষ্য দিচ্ছি যে আল্লাহ ছাড়া কোনো ইলাহ নেই, তিনি একক, তাঁর কোনো শরিক নেই; আর সাক্ষ্য দিচ্ছি যে মুহাম্মাদ তাঁর বান্দা ও রাসূল। হে আল্লাহ, আমাকে তাওবাকারীদের একজন করুন, আর আমাকে পবিত্রতা অর্জনকারীদের একজন করুন।',
  'Entering the mosque, a second dua': 'মসজিদে ঢোকার দ্বিতীয় দোয়া',
  'I seek refuge in Allah the Magnificent, in His noble face and His eternal authority, from Shaytan, the rejected one.': 'আমি মহান আল্লাহর কাছে, তাঁর সম্মানিত চেহারা ও চিরন্তন কর্তৃত্বের কাছে বিতাড়িত শয়তান থেকে আশ্রয় চাই।',
  'Bismillah': 'বিসমিল্লাহ',
  'Before you eat, and when you enter your home':
      'খাওয়ার আগে, আর ঘরে ঢোকার সময়',
  'In the name of Allah.': 'আল্লাহর নামে।',
  'For entering home, the hadith in Muslim says to remember Allah, without fixed words.': 'ঘরে ঢোকার সময় মুসলিমের হাদিসে আল্লাহকে স্মরণ করতে বলা হয়েছে, নির্দিষ্ট শব্দ বলা নেই।',
  'Visiting graves, another wording': 'কবর জিয়ারতের আরেকটি দোয়া',
  'Peace be upon the people of these homes, believers and Muslims. May Allah have mercy on those of us who went first and those who come later. We will join you, if Allah wills.': 'এই ঘরগুলোর মুমিন ও মুসলিম বাসিন্দাদের ওপর শান্তি বর্ষিত হোক। আমাদের মধ্যে যারা আগে গেছেন ও যারা পরে যাবেন, আল্লাহ তাদের সবাইকে দয়া করুন। আল্লাহ চাইলে আমরাও আপনাদের সাথে মিলিত হব।',
  'Placing the dead in the grave': 'মৃতকে কবরে রাখার সময়',
  'As the body is lowered': 'কবরে নামানোর সময়',
  'In the name of Allah, and on the sunnah of the Messenger of Allah.':
      'আল্লাহর নামে, আর আল্লাহর রাসূলের সুন্নাতের ওপর।',
  'After the burial, the Prophet ﷺ told people to ask Allah to forgive the person and keep them firm (Abu Dawud 3221).': 'দাফনের পর নবী ﷺ মৃতের জন্য ক্ষমা চাইতে ও তার দৃঢ়তার জন্য দোয়া করতে বলেছেন (আবু দাউদ ৩২২১)।',
  'Reaching the evening': 'সন্ধ্যায় পৌঁছে',
  'In the evening': 'সন্ধ্যায়',
  'Reaching the morning': 'সকালে পৌঁছে',
  'In the morning': 'সকালে',
  'The hadith gives the evening words in full, and says the Prophet ﷺ said the same in the morning, with this beginning.': 'হাদিসে সন্ধ্যার দোয়াটি পুরো আছে, আর বলা হয়েছে নবী ﷺ সকালেও তা-ই পড়তেন, এই শুরু দিয়ে।',
  'By You we reach the morning': 'আপনার অনুগ্রহে সকালে পৌঁছালাম',
  'O Allah, by You we reach the morning and by You we reach the evening, by You we live and by You we die, and to You is the return.': 'হে আল্লাহ, আপনার অনুগ্রহে আমরা সকালে পৌঁছাই ও আপনার অনুগ্রহে সন্ধ্যায় পৌঁছাই, আপনার ইচ্ছায় বাঁচি ও আপনার ইচ্ছায় মরি, আর আপনার কাছেই ফিরে যাব।',
  'By You we reach the evening': 'আপনার অনুগ্রহে সন্ধ্যায় পৌঁছালাম',
  'O Allah, by You we reach the evening, by You we live and by You we die, and to You is the return.': 'হে আল্লাহ, আপনার অনুগ্রহে আমরা সন্ধ্যায় পৌঁছাই, আপনার ইচ্ছায় বাঁচি ও আপনার ইচ্ছায় মরি, আর আপনার কাছেই ফিরে যাব।',
  'I am pleased with Allah as Lord, with Islam as religion, and with Muhammad as Messenger.': 'আল্লাহকে রব হিসেবে, ইসলামকে দ্বীন হিসেবে ও মুহাম্মাদকে রাসূল হিসেবে পেয়ে আমি সন্তুষ্ট।',
  'For body, hearing and sight': 'শরীর, শ্রবণ ও দৃষ্টির জন্য',
  'O Allah, give me health in my body. O Allah, give me health in my hearing. O Allah, give me health in my sight. There is no god but You.': 'হে আল্লাহ, আমার শরীরে সুস্থতা দিন। হে আল্লাহ, আমার শ্রবণে সুস্থতা দিন। হে আল্লাহ, আমার দৃষ্টিতে সুস্থতা দিন। আপনি ছাড়া কোনো ইলাহ নেই।',
  'Glory and praise be to Allah, as many times as His creation, as much as pleases Him, as heavy as His Throne, and as much as the ink of His words.': 'আল্লাহর পবিত্রতা ও প্রশংসা ঘোষণা করি, তাঁর সৃষ্টির সংখ্যার সমান, তাঁর নিজের সন্তুষ্টির সমান, তাঁর আরশের ওজনের সমান, আর তাঁর কথাগুলোর কালির সমান।',
  'After Fajr prayer': 'ফজরের নামাজের পর',
  'After the salam of Fajr': 'ফজরের সালামের পর',
  'O Allah, I ask You for knowledge that benefits, provision that is good, and deeds that are accepted.': 'হে আল্লাহ, আমি আপনার কাছে উপকারী জ্ঞান, পবিত্র রিজিক ও কবুল হওয়া আমল চাই।',
  'Before you sleep': 'ঘুমানোর আগে',
  'When you lie down': 'বিছানায় শোয়ার সময়',
  'After dusting off the bed': 'বিছানা ঝাড়ার পর',
  'In Your name, my Lord, I lay down my side, and by You I raise it. If You keep my soul, have mercy on it, and if You send it back, guard it as You guard Your righteous servants.': 'হে আমার রব, আপনার নামে আমি পাশ রাখলাম, আর আপনার সাহায্যেই তা ওঠাব। আপনি আমার প্রাণ রেখে দিলে তার ওপর দয়া করুন, আর ফিরিয়ে দিলে তাকে হেফাজত করুন, যেভাবে আপনার নেক বান্দাদের হেফাজত করেন।',
  'The last words before sleep': 'ঘুমের আগের শেষ কথা',
  'Lying on your right side, after wudu': 'ওযু করে, ডান কাতে শুয়ে',
  'O Allah, I have turned my face to You, given my affairs over to You and leaned my back on You, in hope and in fear of You. There is no refuge and no escape from You except to You. O Allah, I believe in Your Book, which You sent down, and in Your Prophet, whom You sent.': 'হে আল্লাহ, আমি আমার চেহারা আপনার দিকে ফেরালাম, আমার সব বিষয় আপনাকে সঁপে দিলাম, আর আপনার ওপরই ভর দিলাম, আপনার প্রতি আশা ও ভয় নিয়ে। আপনার থেকে বাঁচার কোনো আশ্রয় ও পালানোর জায়গা নেই, আপনার কাছে ছাড়া। হে আল্লাহ, আপনি যে কিতাব নাযিল করেছেন তার ওপর আর যে নবী পাঠিয়েছেন তাঁর ওপর আমি ঈমান আনলাম।',
  'The hadith says to make these your last words of the night.':
      'হাদিসে এগুলোকে রাতের শেষ কথা বানাতে বলা হয়েছে।',
  'Hand under the cheek': 'গালের নিচে হাত রেখে',
  'O Allah, protect me from Your punishment on the day You raise Your servants.': 'হে আল্লাহ, যেদিন আপনি আপনার বান্দাদের আবার ওঠাবেন, সেদিন আপনার শাস্তি থেকে আমাকে বাঁচান।',
  'At any time of the day': 'দিনের যেকোনো সময়',
  'Glory be to Allah, and praise be to Him. Glory be to Allah, the Magnificent.':
      'আল্লাহ পবিত্র, আর সব প্রশংসা তাঁর। মহান আল্লাহ পবিত্র।',
  'There is no power or strength except through Allah.':
      'আল্লাহর সাহায্য ছাড়া কোনো উপায় বা শক্তি নেই।',
  'In the adhan, it is the answer to “Hayya alas-salah” and “Hayya alal-falah”. The other lines are repeated as they are.': 'আযানে “হাইয়া আলাস সালাহ” ও “হাইয়া আলাল ফালাহ”-এর জবাবে এটি বলা হয়। বাকি বাক্যগুলো যেমন আছে তেমনই বলতে হয়।',
  'Istighfar and repentance': 'ইস্তিগফার ও তাওবা',
  'I ask forgiveness of Allah, besides whom there is no god, the Ever-Living, the Sustainer of all, and I turn to Him in repentance.': 'আমি আল্লাহর কাছে ক্ষমা চাই, যিনি ছাড়া কোনো ইলাহ নেই, যিনি চিরঞ্জীব, সবকিছুর ধারক; আর আমি তাঁর কাছেই তাওবা করি।',
  'Rabbighfir li wa tub alayya': 'রাব্বিগফির লি ওয়া তুব আলাইয়া',
  'My Lord, forgive me and accept my repentance. You are the One who accepts repentance, the Merciful.': 'হে আমার রব, আমাকে মাফ করুন ও আমার তাওবা কবুল করুন। আপনিই তাওবা কবুলকারী, দয়ালু।',
  'Ibn Umar said they counted the Prophet ﷺ saying this a hundred times in one sitting.':
      'ইবনে উমর (রা.) বলেন, তাঁরা এক বৈঠকে নবী ﷺ-কে এটি একশবার বলতে গুনেছেন।',
  'Salawat, another wording': 'দরুদ, আরেকটি পাঠ',
  'O Allah, send Your prayers on Muhammad, his wives and his children, as You sent them on the family of Ibrahim. And bless Muhammad, his wives and his children, as You blessed the family of Ibrahim. You are worthy of praise, full of glory.': 'হে আল্লাহ, মুহাম্মাদ, তাঁর স্ত্রীগণ ও তাঁর সন্তানদের ওপর রহমত পাঠান, যেমন ইবরাহিমের পরিবারের ওপর পাঠিয়েছেন। আর মুহাম্মাদ, তাঁর স্ত্রীগণ ও তাঁর সন্তানদের বরকত দিন, যেমন ইবরাহিমের পরিবারকে বরকত দিয়েছেন। আপনি প্রশংসার যোগ্য, মহিমাময়।',
  'Short salawat': 'ছোট দরুদ',
  'O Allah, send Your prayers on Muhammad and on the family of Muhammad.':
      'হে আল্লাহ, মুহাম্মাদ ও মুহাম্মাদের পরিবারের ওপর রহমত পাঠান।',
  'Takbir of Eid and Tashriq': 'ঈদ ও তাশরিকের তাকবির',
  'On the days of Eid and Tashriq': 'ঈদ ও তাশরিকের দিনগুলোতে',
  'Allah is the greatest, Allah is the greatest. There is no god but Allah. Allah is the greatest, Allah is the greatest, and praise belongs to Allah.': 'আল্লাহ সবচেয়ে বড়, আল্লাহ সবচেয়ে বড়। আল্লাহ ছাড়া কোনো ইলাহ নেই। আল্লাহ সবচেয়ে বড়, আল্লাহ সবচেয়ে বড়, আর সব প্রশংসা আল্লাহর।',
  'The words of the companion Ibn Mas’ud, on the days of Tashriq. Other wordings are reported too.': 'সাহাবি ইবনে মাসউদ (রা.) তাশরিকের দিনগুলোতে এভাবে বলতেন। অন্য পাঠও বর্ণিত আছে।',
  'At the sacrifice': 'কুরবানির সময়',
  'As you slaughter the animal': 'পশু জবাই করার সময়',
  'In the name of Allah, and Allah is the greatest.':
      'আল্লাহর নামে, আর আল্লাহ সবচেয়ে বড়।',
  'Talbiyah': 'তালবিয়া',
  'In ihram, for Umrah or Hajj': 'উমরা বা হজের ইহরামে',
  'Here I am, O Allah, here I am. Here I am, You have no partner, here I am. Praise and blessings are Yours, and the kingdom. You have no partner.': 'আমি হাজির, হে আল্লাহ, আমি হাজির। আমি হাজির, আপনার কোনো শরিক নেই, আমি হাজির। সব প্রশংসা, নিয়ামত ও রাজত্ব আপনার। আপনার কোনো শরিক নেই।',
  'At night': 'রাতে',
  'Say, “O disbelievers, I do not worship what you worship, nor do you worship what I worship. Never will I worship what you have worshiped, nor will you ever worship what I worship. You have your religion and I have my religion.”': 'হে রাসূল! বল: ‘হে কাফিররা! ‘তোমরা যার (যে সব মূর্তির) ‘ইবাদাত করো আমি তার ‘ইবাদাত করি না। ‘এবং আমি যার (যে আল্লাহর) ‘ইবাদাত করি, তোমরা তার ‘ইবাদাতকারী নও।’ ‘আর তোমরা যার ‘ইবাদাত করছো, আমি তার ‘ইবাদাতকারী নই।’ ‘এবং আমি যার (যে আল্লাহর) ‘ইবাদাত করি, তোমরা তার ‘ইবাদাতকারী নও।’ ‘তোমাদের জন্য তোমাদের দ্বীন, আর আমার জন্য আমার দ্বীন।’',
  'Al-Kafirun': 'আল-কাফিরুন',
  'Say, “He is Allah, the One; Allah, the Eternal Refuge. He neither begets nor is He begotten, and there is none comparable to Him.”': 'হে রাসূল! তুমি বলো: তিনিই আল্লাহ, এক-অদ্বিতীয়। আল্লাহ কারো মুখাপেক্ষী নন, সকলেই তাঁর মুখাপেক্ষী। তিনি কাউকে জন্ম দেননি এবং তাঁকেও জন্ম দেয়া হয়নি। আর তাঁর সমতুল্য-সদৃশ কেউ নেই।',
  'Say, “I seek refuge with the Lord of the daybreak, from the harm of all that He has created; from the harm of darkening [night] when it spreads around, from the harm of the sorceresses who blow on knots, and from the harm of the envier when he envies.”': 'হে রাসূল! বলো: ‘আমি আশ্রয় প্রার্থনা করছি প্রভাতের রবের কাছে, (আল্লাহর নিকট আশ্রয় চাচ্ছি) তিনি যা সৃষ্টি করেছেন তার অনিষ্ট থেকে, আরও (আশ্রয় চাচ্ছি) রাতের অন্ধকারের অনিষ্ট থেকে যখন তা গভীর হয়, আর গিরায় ফুঁ-দানকারী নারীদের অনিষ্ট থেকে, এবং (আশ্রয় চাচ্ছি) হিংসুকের অনিষ্ট থেকে যখন সে হিংসা করে।’',
  'Say, “I seek refuge with the Lord of mankind, the Sovereign of mankind, the God of mankind, from the harm of the retreating whisperer, who whispers into the hearts of mankind, from among jinn and mankind.”': 'হে রাসূল! বলো: ‘আমি আশ্রয় চাই মানুষের রবের কাছে, (আশ্রয় চাই) মানুষের অধিপতির কাছে, (আশ্রয় চাই) মানুষের ইলাহ’র (সত্য উপাস্যের) কাছে, (আরও আশ্রয় চাই) কুমন্ত্রণাদাতা শয়তানের অনিষ্ট থেকে, যে (কুমন্ত্রণা দিয়ে) দ্রুত আত্মগোপন করে। যে মানুষের অন্তরে কুমন্ত্রণা দেয়, (মানুষের অন্তরে কুমন্ত্রণা দানকারী শয়তান) জিনদের মধ্য থেকেও হতে পারে এবং মানুষের মধ্য থেকেও।’',
  'Short dhikr': 'ছোট যিকির',
  'Eid, Hajj and Umrah': 'ঈদ, হজ ও উমরা',
  'Surahs and verses': 'সূরা ও আয়াত',
  // The Quran, ayah by ayah.
  'Allah: none has the right to be worshiped except Him, the Ever-Living, All-Sustaining. Neither drowsiness nor sleep overtakes Him. To Him belongs all that is in the heavens and all that is on earth. Who is there that can intercede with Him except with His permission? He knows what was before them and what will be after them, while they encompass nothing of His knowledge, except what He wills. His Kursī [i.e., footstool] extends over the heavens and earth, and the safeguarding of both does not weary Him, for He is the Most High, the Most Great.': 'আল্লাহ, তিনি ছাড়া কোনো সত্য ইলাহ নেই। তিনি চিরঞ্জীব, সর্বসত্তার রক্ষণাবেক্ষণকারী, ধারক। তাঁকে তন্দ্রাও স্পর্শ করতে পারে না, নিদ্রাও না। আসমানসমূহে যা রয়েছে ও জমিনে যা রয়েছে, সবই তাঁর । এমন কে আছে , যে তাঁর অনুমতি ব্যতীত তাঁর কাছে সুপারিশ করতে পারে ? তাদের সামনে ও পেছনে যা কিছু আছে, তিনি তা সবই জানেন। আর তিনি যা ইচ্ছে করেন তা ছাড়া তারা তাঁর জ্ঞানের কোনো কিছুকেই আয়ত্ত করতে পারে না। তাঁর ‘কুরসী’ আসমানসমূহ ও জমিনকে পরিব্যাপ্ত করে আছে। আর এ দুটোর রক্ষণাবেক্ষণ তাঁকে ক্লান্ত-পরিশ্রান্ত করে না। আর তিনি সুউচ্চ সুমহান।',
  'The Messenger believes in what has been sent down to him from his Lord, as do the believers. All of them believe in Allah, His angels, His Books, and His messengers, [saying], “We make no distinction between any of His messengers.” And they say, “We hear and obey. Grant us Your forgiveness, our Lord, and to You is the [final] destination.”': 'রাসূল (মুহাম্মাদ সাল্লাল্লাহু আলাইহি ওয়াসাল্লাম)-এর ওপর তাঁর রবের পক্ষ থেকে যা নাযিল করা হয়েছে, তিনি তাতে ঈমান এনেছেন; আর মুমিনরাও ঈমান এনেছেন। তাদের প্রত্যেকেই আল্লাহ, তাঁর ফিরিশতাগণ, তাঁর কিতাবসমূহ এবং তাঁর রাসূলগণের ওপর ঈমান এনেছেন। (তারা বলে:) আমরা তাঁর কোনো রাসূলের মধ্যে তারতম্য করি না। আর তারা বলে: আমরা শুনেছি ও আনুগত্য করেছি। হে আমাদের রব! আমরা আপনার ক্ষমা প্রার্থনা করি, আর আপনার কাছেই আমাদের প্রত্যাবর্তন।',
  'Allah does not burden any soul beyond its capacity. In its favor is what it has earned, and against it is what it has incurred. “Our Lord, do not hold us accountable if we forget or fall into error. Our Lord, do not place on us a burden like the one You placed on those before us. Our Lord, do not burden us with that which we cannot bear. Pardon us, forgive us, and have mercy on us. You are our Protector, so give us victory over the disbelieving people.”': 'আল্লাহ কখনোই কাউকে তার সাধ্যাতীত কোনো দায়িত্ব চাপিয়ে দেন না। সে ভালো যা কিছু উপার্জন করে তার প্রতিফল তারই, আর মন্দ যা কামাই করে তার প্রতিফলও তার উপরই বর্তায়। ‘হে আমাদের রব! যদি আমরা কিছু ভুলে যাই অথবা ভুল করি তবে আপনি আমাদেরকে পাকড়াও করবেন না। ‘হে আমাদের রব! আমাদের পূর্ববর্তীগণের উপর যেমন বোঝা চাপিয়ে দিয়েছিলেন, আমাদের উপর তেমন বোঝা চাপিয়ে দিবেন না। হে আমাদের রব! আপনি আমাদেরকে এমন কিছু বহন করাবেন না যার সামর্থ্য আমাদের নাই। আমাদের গুনাহসমূহ মোচন করুন, আমাদেরকে ক্ষমা করুন এবং আমাদের প্রতি দয়া করুন। আপনিই তো আমাদের অভিভাবক। অতএব, কাফির সম্প্রদায়ের বিরুদ্ধে আমাদেরকে সাহায্য করুন।’',
  'Say, “He is Allah, the One;':
      'হে রাসূল! তুমি বলো: তিনিই আল্লাহ, এক-অদ্বিতীয়।',
  'Allah, the Eternal Refuge.':
      'আল্লাহ কারো মুখাপেক্ষী নন, সকলেই তাঁর মুখাপেক্ষী।',
  'He neither begets nor is He begotten,':
      'তিনি কাউকে জন্ম দেননি এবং তাঁকেও জন্ম দেয়া হয়নি।',
  'and there is none comparable to Him.”': 'আর তাঁর সমতুল্য-সদৃশ কেউ নেই।',
  'Say, “I seek refuge with the Lord of the daybreak,':
      'হে রাসূল! বলো: ‘আমি আশ্রয় প্রার্থনা করছি প্রভাতের রবের কাছে,',
  'from the harm of all that He has created;':
      '(আল্লাহর নিকট আশ্রয় চাচ্ছি) তিনি যা সৃষ্টি করেছেন তার অনিষ্ট থেকে,',
  'from the harm of darkening [night] when it spreads around,':
      'আরও (আশ্রয় চাচ্ছি) রাতের অন্ধকারের অনিষ্ট থেকে যখন তা গভীর হয়,',
  'from the harm of the sorceresses who blow on knots,':
      'আর গিরায় ফুঁ-দানকারী নারীদের অনিষ্ট থেকে,',
  'and from the harm of the envier when he envies.”':
      'এবং (আশ্রয় চাচ্ছি) হিংসুকের অনিষ্ট থেকে যখন সে হিংসা করে।’',
  'Say, “I seek refuge with the Lord of mankind,':
      'হে রাসূল! বলো: ‘আমি আশ্রয় চাই মানুষের রবের কাছে,',
  'the Sovereign of mankind,': '(আশ্রয় চাই) মানুষের অধিপতির কাছে,',
  'the God of mankind,': '(আশ্রয় চাই) মানুষের ইলাহ’র (সত্য উপাস্যের) কাছে,',
  'from the harm of the retreating whisperer,': '(আরও আশ্রয় চাই) কুমন্ত্রণাদাতা শয়তানের অনিষ্ট থেকে, যে (কুমন্ত্রণা দিয়ে) দ্রুত আত্মগোপন করে।',
  'who whispers into the hearts of mankind,':
      'যে মানুষের অন্তরে কুমন্ত্রণা দেয়,',
  'from among jinn and mankind.”': '(মানুষের অন্তরে কুমন্ত্রণা দানকারী শয়তান) জিনদের মধ্য থেকেও হতে পারে এবং মানুষের মধ্য থেকেও।’',
};
