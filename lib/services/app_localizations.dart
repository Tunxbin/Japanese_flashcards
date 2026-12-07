import "package:flutter/material.dart";

final ValueNotifier<Locale> appLocale = ValueNotifier(const Locale("en"));

extension AppTranslations on String {
  String tr(BuildContext context) {
    final String languageCode = Localizations.localeOf(context).languageCode;
    if (languageCode != "vi") {
      return this;
    }

    if (startsWith("Released under ")) {
      return "Phát hành theo giấy phép ${substring("Released under ".length)}";
    }
    if (startsWith("Deck ") && endsWith(" cleared successfully")) {
      return "Đã xóa bộ thẻ ${substring("Deck ".length, length - " cleared successfully".length)}";
    }
    if (startsWith("Deck ") && endsWith(" is empty")) {
      return "Bộ thẻ ${substring("Deck ".length, length - " is empty".length)} đang trống";
    }
    if (startsWith("Lesson ") && endsWith(" reset successfully")) {
      return "Đã đặt lại bài ${substring("Lesson ".length, length - " reset successfully".length)}";
    }
    if (startsWith("Lesson ")) {
      return replaceFirst("Lesson ", "Bài ");
    }
    if (startsWith("Book ")) {
      final String book = substring("Book ".length);
      final String bookNumber = switch (book) {
        "One" => "I",
        "Two" => "II",
        _ => book,
      };
      return "Quyển $bookNumber";
    }
    if (startsWith("Deck ")) {
      return replaceFirst("Deck ", "Bộ thẻ ");
    }
    if (startsWith("Reset progress for lesson ") && endsWith(" ?")) {
      return "Đặt lại tiến độ của bài ${substring("Reset progress for lesson ".length, length - 2)}?";
    }

    return _vietnamese[this] ?? this;
  }
}

const Map<String, String> _vietnamese = {
  "Settings": "Cài đặt",
  "Common": "Chung",
  "Design": "Thiết kế",
  "Fonts": "Phông chữ",
  "Other": "Khác",
  "Flashcards": "Thẻ ghi nhớ",
  "Color palette": "Bảng màu",
  "Design language": "Phong cách thiết kế",
  "Design inspired by ": "Thiết kế lấy cảm hứng từ ",
  "Primarily drawn from ": "Chủ yếu lấy từ ",
  "Influenced by ": "Chịu ảnh hưởng từ ",
  "Lexicon": "Từ vựng",
  "Vocabulary and meanings from the Anki deck provided for this build.":
      "Từ vựng và nghĩa được lấy từ bộ thẻ Anki được cung cấp cho bản này.",
  "Source": "Nguồn",
  "Expanding on ": "Phát triển dựa trên ",
  "'s English みんなの日本語 vocabulary list":
      " – danh sách từ vựng tiếng Anh Minna no Nihongo",
  "Adapted from ": "Phỏng theo ",
  " by 201 Factory": " của 201 Factory",
  "Language": "Ngôn ngữ thẻ",
  "Side": "Hướng",
  "Edition": "Ấn bản",
  "Configure the edition for each book": "Chọn ấn bản cho từng quyển",
  "Performance mode": "Chế độ hiệu năng",
  "Reduce the number of flashcards rendered at once":
      "Giảm số thẻ hiển thị cùng lúc",
  "High contrast": "Tương phản cao",
  "Remove lower-contrast flashcard colors":
      "Loại bỏ màu thẻ có độ tương phản thấp",
  "Flashcards – Front": "Thẻ ghi nhớ – Mặt trước",
  "Flashcards – Back": "Thẻ ghi nhớ – Mặt sau",
  "Rōmaji": "Romaji",
  "Meaning": "Nghĩa",
  "Data": "Dữ liệu",
  "Import": "Nhập",
  "Import your progress from a file": "Nhập tiến độ học từ tệp",
  "Import Anki deck": "Nhập bộ thẻ Anki",
  "Add Anki decks as vocabulary lessons":
      "Thêm các bộ thẻ Anki thành bài từ vựng",
  "Could not import Anki file": "Không thể nhập tệp Anki",
  "No vocabulary cards with Japanese and meaning fields were found.":
      "Không tìm thấy thẻ có cả từ tiếng Nhật và nghĩa.",
  "No Anki collection database was found.":
      "Không tìm thấy cơ sở dữ liệu Anki trong tệp.",
  "The imported deck could not be saved in local storage.":
      "Không thể lưu bộ thẻ đã nhập vào bộ nhớ thiết bị.",
  "Play pronunciation": "Phát âm",
  "Could not play pronunciation": "Không thể phát âm thanh",
  "Could not read the file": "Không thể đọc tệp",
  "Export": "Xuất",
  "Export your progress to a file": "Xuất tiến độ học ra tệp",
  "About": "Thông tin",
  "Download the APKs": "Tải tệp APK",
  "Bugs": "Báo lỗi",
  "Found one ? Report it here !": "Phát hiện lỗi? Báo cáo tại đây!",
  "Code": "Mã nguồn",
  "Dataset": "Bộ dữ liệu",
  "Available on GitHub": "Có trên GitHub",
  "Libraries": "Thư viện",
  "List and open-source licenses":
      "Danh sách thư viện và giấy phép mã nguồn mở",
  "Credits": "Ghi công",
  "Reset ?": "Đặt lại?",
  "Reset": "Đặt lại",
  "This cannot be undone": "Không thể hoàn tác thao tác này",
  "Reset your progress": "Đặt lại tiến độ học",
  "Version": "Phiên bản",
  "Interface language": "Ngôn ngữ giao diện",
  "Flashcard language": "Ngôn ngữ thẻ",
  "Dark mode": "Chế độ tối",
  "Use a dark color scheme throughout the app":
      "Dùng bảng màu tối cho toàn bộ ứng dụng",
  "Grammar": "Ngữ pháp",
  "Grammar · 00": "Ngữ pháp · Bài 00",
  "grammar entries": "mục ngữ pháp",
  "Done": "Xong",
  "Language selection": "Chọn ngôn ngữ",
  "Select a display language for flashcards.":
      "Chọn ngôn ngữ hiển thị nghĩa trên thẻ.",
  "This will not affect the rest of the app.":
      "Cài đặt này không ảnh hưởng đến ngôn ngữ giao diện.",
  "Side selection": "Chọn bên",
  "Select the side to mark flashcards as correct. This is where you should send the card when you know the word.":
      "Chọn phía để đánh dấu thẻ là đúng. Khi đã nhớ từ, hãy vuốt thẻ về phía đó.",
  "Left swipe": "Vuốt sang trái",
  "Right swipe": "Vuốt sang phải",
  "Left": "Trái",
  "Right": "Phải",
  "left": "trái",
  "right": "phải",
  "Correct": "Đúng",
  "Incorrect": "Sai",
  "First": "Thứ nhất",
  "Second": "Thứ hai",
  "Edition selection ": "Chọn ấn bản ",
  "Select your preferred edition for each book. The second edition should be suitable for most users.":
      "Chọn ấn bản bạn muốn dùng cho từng quyển. Ấn bản thứ hai phù hợp với hầu hết người học.",
  "First edition (年)": "Ấn bản thứ nhất (年)",
  "Second edition (年)": "Ấn bản thứ hai (年)",
  "Lesson 01 to 25": "Bài 01 đến 25",
  "Lesson 26 to 50": "Bài 26 đến 50",
  "Quiz": "Kiểm tra",
  "Review": "Ôn tập",
  "Mastered": "Đã thuộc",
  "Total": "Tổng",
  "All": "Tất cả",
  "None": "Không có",
  "Misc.": "Khác",
  "What is this ?": "Đây là gì?",
  "Reviews": "Ôn tập",
  " function like regular quizzes, but use words from decks (namely ":
      " hoạt động như bài kiểm tra thông thường nhưng sử dụng từ trong các bộ thẻ (cụ thể là ",
  ", ": ", ",
  " and ": " và ",
  ") instead of lessons. You can add words to these during a quiz, or select some individually in each lesson's contents page.":
      ") thay vì bài học. Bạn có thể thêm từ vào bộ thẻ trong lúc kiểm tra hoặc chọn từ trong trang nội dung của từng bài.",
  "Your standard flashcards quiz": "Bài kiểm tra thẻ ghi nhớ thông thường",
  "Hint —": "Gợi ý —",
  "arrow keys": "phím mũi tên",
  "spacebar": "phím cách",
  "Order": "Thứ tự",
  "Order in which words will be drawn from the deck.\nDoes not apply to endless mode.":
      "Thứ tự rút từ trong bộ thẻ.\nKhông áp dụng cho chế độ vô tận.",
  "Insertion": "Theo thứ tự thêm",
  "Draw words in insertion order": "Rút từ theo thứ tự đã thêm",
  "Random": "Ngẫu nhiên",
  "Draw words in random order": "Rút từ theo thứ tự ngẫu nhiên",
  "Words": "Từ",
  "Number of words to draw for each quiz. The":
      "Số từ rút cho mỗi lượt kiểm tra. Nút",
  "button will have all words from every selected lessons drawn.":
      "sẽ rút toàn bộ từ trong các bài đã chọn.",
  "Whole selection": "Toàn bộ mục đã chọn",
  " whole selection ": " toàn bộ mục đã chọn ",
  "Auto-remove": "Tự động xóa",
  "Enable for endless reviews": "Bật cho chế độ ôn tập vô tận",
  "Endless mode": "Chế độ vô tận",
  "Keeps the review going so long as each word from the deck hasn't been answered correctly. Incorrect answers ":
      "Tiếp tục ôn tập cho đến khi trả lời đúng mọi từ trong bộ thẻ. Câu trả lời sai ",
  "do not": "không",
  "Reviews will be endless": "Lượt ôn tập sẽ kéo dài vô tận",
  "This is intended to help you quickly memorise exactly what you need and without having to worry about making mistakes. Once you reach the end of the quiz, you're all set !":
      "Tính năng này giúp bạn nhanh chóng ghi nhớ đúng những gì cần học mà không phải lo lắng về việc trả lời sai. Khi hoàn tất lượt kiểm tra, bạn đã sẵn sàng!",
  " This is intended to help you quickly memorise exactly what you need and without having to worry about making mistakes. Once you reach the end of the quiz, you're all set !":
      " Tính năng này giúp bạn nhanh chóng ghi nhớ đúng những gì cần học mà không phải lo lắng về việc trả lời sai. Khi hoàn tất lượt kiểm tra, bạn đã sẵn sàng!",
  "Filtering": "Lọc từ",
  "Filter to apply when drawing words.\n": "Bộ lọc áp dụng khi rút từ.\n",
  "mastered": "đã thuộc",
  "Each word is scored from zero to three : ":
      "Mỗi từ được chấm từ không đến ba: ",
  " for a correct answer, ": " khi trả lời đúng, ",
  " for an incorrect one. Are flagged as ":
      " khi trả lời sai. Từ được đánh dấu ",
  " all words with a score of ": " cho tất cả từ đạt điểm ",
  " decrease words' scores.\n": " không làm giảm điểm của từ.\n",
  ": remove (": ": xóa (",
  ") words from the deck when answered correctly. Incorrect answers leave the deck unchanged (":
      ") từ khỏi bộ thẻ khi trả lời đúng. Trả lời sai sẽ không làm thay đổi bộ thẻ (",
  ").": ").",
  " twice to clear all words from the corresponding deck.":
      " hai lần để xóa toàn bộ từ trong bộ thẻ tương ứng.",
  ". Swipe ": ". Vuốt ",
  " when you know the word, ": " khi bạn nhớ từ, ",
  " when you don't. Change this behaviour in the settings and edit what appears on each side of the card.\n":
      " khi chưa nhớ. Bạn có thể đổi thao tác này trong cài đặt và chọn nội dung hiển thị ở mỗi mặt thẻ.\n",
  " Try using the ": " Hãy thử dùng ",
  " and the ": " và ",
  " to control the cards.": " để điều khiển thẻ.",
  "Include all words": "Bao gồm tất cả từ",
  "Exclude mastered words": "Loại các từ đã thuộc",
  "Deck": "Bộ thẻ",
  "Review mode": "Kiểu ôn tập",
  "Deck review": "Ôn tập bộ thẻ",
  "Multiple choice": "Trắc nghiệm",
  "Writing practice": "Luyện viết",
  "Practice settings": "Cài đặt luyện tập",
  "Show kana above kanji": "Hiện kana phía trên kanji",
  "Display a kana reading above Japanese prompts.":
      "Hiện cách đọc kana phía trên câu hỏi tiếng Nhật.",
  "Write the Japanese word": "Nhập từ tiếng Nhật",
  "Submit answer": "Nộp đáp án",
  "Enter an answer first.": "Hãy nhập đáp án trước.",
  "Select at least one lesson with vocabulary.":
      "Hãy chọn ít nhất một bài có từ vựng.",
  "Multiple-choice settings": "Cài đặt trắc nghiệm",
  "Uses the lessons selected on the home screen.":
      "Dùng các bài học được chọn ở màn hình chính.",
  "Continue until you exit.": "Tiếp tục cho đến khi bạn thoát.",
  "Number of questions": "Số câu hỏi",
  "Select lessons with at least four distinct answers.":
      "Chọn bài học có ít nhất bốn đáp án khác nhau.",
  "Results": "Kết quả",
  "Correct!": "Chính xác!",
  "Incorrect.": "Sai.",
  "Correct answer:": "Đáp án đúng:",
  "See results": "Xem kết quả",
  "Next question": "Câu tiếp theo",
  "Could not open Mazii": "Không thể mở Mazii",
  "Try again": "Làm lại",
  "Question": "Câu",
  "Deck to use for the review. Tap the ": "Bộ thẻ dùng để ôn tập. Nhấn ",
  "clear button": "nút xóa",
  "(remove from the deck)": "(xóa khỏi bộ thẻ)",
  "(keep in the deck)": "(giữ lại trong bộ thẻ)",
  "CLEAR": "XÓA",
  "Sure ?": "Bạn chắc chứ?",
  "Select a deck to add words to.": "Chọn bộ thẻ để thêm từ.",
  "Add to deck": "Thêm vào bộ thẻ",
  "Remove from deck": "Xóa khỏi bộ thẻ",
  "REPLAY QUIZ": "LÀM LẠI",
  "CLEAR DECK": "XÓA BỘ THẺ",
  "MAIN MENU": "TRANG CHỦ",
  "You've mastered all the words in your selection. Check the filter you set !":
      "Bạn đã thuộc tất cả từ đã chọn. Hãy kiểm tra bộ lọc!",
  "Select a lesson first": "Trước tiên hãy chọn một bài",
  "Current selection": "Mục đã chọn",
  "Select the lessons you want to be quizzed on.":
      "Chọn các bài bạn muốn làm kiểm tra.",
  " Long press": " Nhấn giữ",
  " on a lesson to reveal its contents.": " vào bài học để xem nội dung.",
  "Lessons": "Bài học",
  "Statistics": "Thống kê",
  "You have mastered ": "Bạn đã thuộc ",
  " words out of ": " từ trên tổng số ",
  " in this lesson.\nTaking scores into account, this equates to ":
      " trong bài này.\nTính cả điểm số, tỷ lệ hoàn thành là ",
  " completion.": ".",
  "Use the buttons to the side of each word to ":
      "Dùng các nút bên cạnh mỗi từ để ",
  " or ": " hoặc ",
  " it from a deck.": " từ trong bộ thẻ.",
  "RESET": "ĐẶT LẠI",
  "add": "thêm",
  "remove": "xóa",
  "Score": "Điểm",
  "Oh, hi there !": "Chào bạn!",
  "So, I see you're using the Minna no Nihongo Shokyū I & II textbooks ?":
      "Bạn đang học theo giáo trình Minna no Nihongo Shokyū I & II phải không?",
  "Ah, and you could use some help to memorise all of that spooky vocabulary.":
      "Có vẻ bạn cần trợ giúp ghi nhớ lượng từ vựng khá lớn nhỉ.",
  "Hehe, I just so happen to have a set of flashcards waiting for you !":
      "May quá, mình có sẵn bộ thẻ ghi nhớ dành cho bạn đây!",
  "First, let's get the formalities out of the way.":
      "Trước tiên, hãy hoàn tất vài bước thiết lập nhé.",
  "I use Android, btw": "Mình dùng Android",
  "Hello !": "Bắt đầu!",
  "Yup": "Đúng vậy",
  "Definitely": "Chắc chắn rồi",
  "No way ?": "Thật sao?",
  "Next": "Tiếp",
  "Top": "Lên đầu",
};
