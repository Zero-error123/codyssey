# WordPress + MariaDB 멀티 컨테이너 실습

## 왜 이 조합인가

WordPress는 게시글, 사용자, 관리자 화면, 테마 구조가 이미 구현된 CMS다.
첫 접속에서 사이트 이름과 관리자 계정을 설정하면 바로 게시글을 작성할 수
있다. 이번 실습에서는 애플리케이션 코드를 만드는 대신 두 컨테이너가
통신하고 데이터가 보존되는 구조에 집중한다.

```text
브라우저 localhost:8088
          │
          ▼
wordpress:80 ── db:3306 ──▶ MariaDB
     │                         │
wordpress_data              db_data
```

- `wordpress`에는 Apache, PHP, WordPress 애플리케이션이 들어 있다.
- `db`에는 게시글, 사용자, 댓글, 설정 같은 구조화된 데이터가 저장된다.
- `wordpress_data`에는 업로드, 플러그인, 테마와 WordPress 파일이 남는다.
- `db_data`에는 MariaDB 데이터 파일이 남는다.
- DB는 호스트 포트를 공개하지 않고 Compose 내부 네트워크에서만 접근한다.

## 가장 빠른 실행

```bash
make wp-up
make wp-ps
make wp-check
make wp-open
```

처음 `make wp-up`을 실행하면 `.env.wordpress`가 자동으로 생성된다. 이 파일은
Git에서 제외되며 권한은 `600`이다. 실제 비밀번호는 출력하지 않는다.

브라우저에서 다음 초기 설정만 완료한다.

1. 언어 선택
2. 사이트 제목 입력
3. 관리자 사용자명과 강한 비밀번호 설정
4. 이메일 입력
5. WordPress 설치
6. 테스트 게시글 한 개 작성

관리자 비밀번호나 이메일이 캡처에 보이지 않게 주의한다.

## 핵심 네트워크 포인트

WordPress의 DB 주소는 `localhost`가 아니라 다음과 같다.

```text
db:3306
```

컨테이너에서 `localhost`는 그 컨테이너 자신이다. `db`는 Compose 서비스
이름이며 Compose 내부 DNS가 MariaDB 컨테이너 주소로 변환한다. 컨테이너가
재생성되어 IP가 바뀌어도 서비스 이름은 유지된다.

## 운영 명령

```bash
make wp-up          # 시작
make wp-ps          # 상태
make wp-logs-once   # 최근 로그
make wp-logs        # 로그 계속 보기, Ctrl+C로 종료
make wp-restart     # 재시작
make wp-down        # 컨테이너 제거, 데이터 보존
```

전체 자동 실습은 다음 명령으로 실행한다.

```bash
make wp-lab
```

이 명령은 다음을 실제로 검증하고 로그를 만든다.

1. WordPress와 MariaDB가 healthy 상태인지 확인
2. `db` 서비스 이름이 내부 IP로 해석되는지 확인
3. WordPress 컨테이너에서 MariaDB에 `SELECT 1` 실행
4. DB에 증거 행 저장
5. `docker compose down`으로 컨테이너와 네트워크 제거
6. 다시 `up`한 뒤 같은 증거 행 조회

결과는 `evidence/logs/wordpress-compose-lab.log`에 저장된다.

## 데이터 삭제 주의

`make wp-down`은 볼륨을 보존한다. 아래 명령은 게시글, 설정, 업로드를 포함한
실습 데이터를 모두 삭제하므로 처음부터 다시 시작할 때만 실행한다.

```bash
make wp-destroy CONFIRM=destroy
```

## 공식 참고 문서

- [Docker WordPress 샘플](https://docs.docker.com/reference/samples/wordpress/)
- [Compose 서비스명 기반 네트워킹](https://docs.docker.com/compose/how-tos/networking/)
