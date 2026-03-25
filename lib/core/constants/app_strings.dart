abstract class AppStrings {
  static const String appName = '프로틴타임';

  // 인증
  static const String login = '로그인';
  static const String register = '회원가입';
  static const String logout = '로그아웃';
  static const String email = '이메일';
  static const String password = '비밀번호';
  static const String passwordConfirm = '비밀번호 확인';
  static const String verificationCode = '인증번호';
  static const String sendCode = '인증번호 발송';
  static const String kakaoLogin = '카카오로 시작하기';

  // 에러 메시지
  static const String errRequired = '값을 입력해주세요';
  static const String errOutOfRange = '값이 범위 밖입니다';
  static const String errPasswordMismatch = '비밀번호가 다릅니다';
  static const String errEmailAlreadyInUse = '이미 가입된 이메일입니다';
  static const String errWrongCredentials = '아이디, 비밀번호를 확인해 주세요';
  static const String errWeakPassword = '비밀번호는 6자 이상이어야 합니다';
  static const String errVerificationExpired = '인증번호가 만료됐습니다. 다시 시도해주세요';

  // 온보딩
  static const String onboardingTitle = '프로필 설정';
  static const String height = '키 (cm)';
  static const String weight = '몸무게 (kg)';
  static const String muscleMass = '근육량 (kg)';
  static const String age = '나이';
  static const String purpose = '섭취 목적';
  static const String dailyIntakeCount = '하루 섭취 횟수';
  static const String skip = '건너뛰기';
  static const String next = '다음';
  static const String done = '완료';

  // 홈
  static const String todayGoal = '오늘 목표';
  static const String achievement = '달성률';
  static const String nextIntake = '다음 섭취까지';
  static const String todayIntake = '오늘 섭취 기록';

  // 공통
  static const String save = '저장';
  static const String cancel = '취소';
  static const String confirm = '확인';
  static const String apply = '적용';
  static const String edit = '수정';
  static const String loading = '로딩 중...';
  static const String noData = '기록이 없습니다';
  static const String networkError = '네트워크 오류가 발생했습니다';
  static const String unknownError = '오류가 발생했습니다. 다시 시도해주세요';
}
