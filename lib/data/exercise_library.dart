/// 문제 유형별 규칙 기반 운동 추천. GPT API 키가 없거나 호출 실패 시 폴백으로 사용된다.
library exercise_library;

enum ProblemType {
  kneeValgus, // 무릎이 안쪽으로 모임
  ankleStiffness, // 발목 유연성 부족
  excessiveForwardLean, // 허리가 많이 숙여짐 / 상체 과도한 전방 기울기
  shallowDepth, // 스쿼트 깊이 부족
}

class ExerciseStep {
  final String title;
  final List<String> steps;
  final String repsAndSets;

  const ExerciseStep({
    required this.title,
    required this.steps,
    required this.repsAndSets,
  });
}

class ExerciseLibrary {
  static const Map<String, ExerciseStep> catalog = {
    '힙 브릿지': ExerciseStep(
      title: '힙 브릿지',
      steps: ['등을 바닥에 댄다.', '무릎을 세운다.', '엉덩이를 들어 올린다.'],
      repsAndSets: '10회 × 3세트',
    ),
    '클램쉘': ExerciseStep(
      title: '클램쉘',
      steps: ['옆으로 누워 무릎을 굽힌다.', '발은 붙인 채 위쪽 무릎만 벌린다.', '천천히 제자리로 돌아온다.'],
      repsAndSets: '15회 × 3세트 (양쪽)',
    ),
    '몬스터 워크': ExerciseStep(
      title: '몬스터 워크',
      steps: ['미니밴드를 무릎 위에 착용한다.', '무릎을 살짝 굽힌 자세를 유지한다.', '옆으로 걸음을 걷는다.'],
      repsAndSets: '10걸음 × 3세트 (양방향)',
    ),
    '발목 스트레칭': ExerciseStep(
      title: '발목 스트레칭',
      steps: ['벽 앞에 선다.', '한쪽 무릎을 벽 쪽으로 굽히며 발뒤꿈치는 바닥에 붙인다.', '종아리가 늘어나는 느낌을 유지한다.'],
      repsAndSets: '20초 유지 × 3세트 (양쪽)',
    ),
    '종아리 스트레칭': ExerciseStep(
      title: '종아리 스트레칭',
      steps: ['한 발을 뒤로 뻗는다.', '뒷발 뒤꿈치를 바닥에 붙인 채 체중을 앞으로 싣는다.', '종아리 뒤쪽이 늘어나는 느낌을 유지한다.'],
      repsAndSets: '20초 유지 × 3세트 (양쪽)',
    ),
    '코어 운동': ExerciseStep(
      title: '코어 운동(데드버그)',
      steps: ['바닥에 누워 팔다리를 천장으로 든다.', '반대쪽 팔다리를 천천히 뻗는다.', '허리가 뜨지 않게 코어에 힘을 유지한다.'],
      repsAndSets: '10회 × 3세트 (양쪽)',
    ),
    '플랭크': ExerciseStep(
      title: '플랭크',
      steps: ['팔꿈치와 발끝으로 몸을 지탱한다.', '머리부터 발끝까지 일직선을 유지한다.', '복부와 엉덩이에 힘을 준다.'],
      repsAndSets: '30초 유지 × 3세트',
    ),
  };

  static const Map<ProblemType, List<String>> problemToExercises = {
    ProblemType.kneeValgus: ['힙 브릿지', '클램쉘', '몬스터 워크'],
    ProblemType.ankleStiffness: ['발목 스트레칭', '종아리 스트레칭'],
    ProblemType.excessiveForwardLean: ['코어 운동', '플랭크'],
    ProblemType.shallowDepth: ['발목 스트레칭', '코어 운동'],
  };

  static List<ExerciseStep> exercisesFor(List<ProblemType> problems) {
    final names = <String>{};
    for (final p in problems) {
      names.addAll(problemToExercises[p] ?? []);
    }
    return names.map((n) => catalog[n]!).toList();
  }
}
