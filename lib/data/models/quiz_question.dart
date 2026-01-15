class QuizQuestion {
  final String question;
  final List<String> options;
  final int correctIndex;
  final String hint;
  final String rationale;

  QuizQuestion({
    required this.question,
    required this.options,
    required this.correctIndex,
    required this.hint,
    required this.rationale,
  });
}

class QuizData {
  static List<QuizQuestion> getWeeklyQuestions() {
    return [
      QuizQuestion(
        question: "Demir Suresi'nin (Hadid) Kur'an'daki sıra numarası kaçtır?",
        options: ["25", "57", "16", "114"],
        correctIndex: 1,
        hint: "Demirin ebced değeriyle aynıdır.",
        rationale: "Hadid Suresi Kur'an'ın 57. suresidir ve 'Demir' anlamına gelir.",
      ),
      QuizQuestion(
        question: "Hangi surenin numarası bal arısının (işçi arı) kromozom sayısıyla aynıdır?",
        options: ["Bakara", "Nahl", "Al-i İmran", "Kevser"],
        correctIndex: 1,
        hint: "Bal arısı anlamına gelen sure.",
        rationale: "Nahl Suresi 16. suredir ve dişi bal arılarının 16 kromozomu vardır.",
      ),
    ];
  }
}
