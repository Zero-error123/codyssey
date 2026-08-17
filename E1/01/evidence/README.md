# 증거 자료 안내

- [`logs/cli-and-permissions.log`](logs/cli-and-permissions.log): 기본 CLI 조작과
  파일·디렉터리 권한 변경 전/후
- [`logs/docker-lab.log`](logs/docker-lab.log): Docker 설치 점검, 이미지,
  컨테이너, 로그, 리소스, 포트, 바인드 마운트, 볼륨 검증
- [`logs/git-and-github.log`](logs/git-and-github.log): Git 사용자 설정(이메일
  마스킹), 기본 브랜치, 원격 저장소 및 GitHub 인증 상태
- [`logs/github-ssh-push.log`](logs/github-ssh-push.log): 전용 SSH 키의
  `Zero-error123` 인증, SSH 원격 주소, 실제 `main` push와 공개 경로 확인
- [`logs/troubleshooting-port-conflict.log`](logs/troubleshooting-port-conflict.log):
  사용 중인 8080 포트 충돌 재현, 원인 확인, 8086 포트 우회
- [`logs/troubleshooting-docker-engine.log`](logs/troubleshooting-docker-engine.log):
  Docker Engine socket 무응답과 디스크 부족 기록 확인, Desktop 재시작 후
  WordPress·MariaDB 및 전체 자동 검증 복구
- [`logs/compose-bonus.log`](logs/compose-bonus.log): 환경 변수로 호스트 포트를
  주입하고 Compose `up`, `ps`, `logs`, `down`을 실행한 선택 과제
- [`logs/wordpress-compose-lab.log`](logs/wordpress-compose-lab.log):
  WordPress + MariaDB 상태, `db` 서비스명 DNS, 실제 SQL 연결, 컨테이너 교체
  전후 데이터 유지
- `screenshots/browser-localhost-8080.png`: 주소창의 `localhost:8080`과 웹
  응답 화면
- `screenshots/vscode-github-connection.png`: VS Code의 GitHub 로그인 및
  `codyssey/main` 저장소 연동 화면. 과제와 무관한 다른 계정명은 마스킹함
- `screenshots/wordpress-localhost-8088.png`: 주소창의 `localhost:8088`과
  WordPress 게시글 화면

이미지는 GUI·접속 상태를 증명한다. 공개 저장소에 올리기 전에
알림, 다른 탭, 이메일, 토큰, 인증 코드가 보이지 않는지 반드시 확인한다.
