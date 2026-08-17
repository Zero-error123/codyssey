# 내 컴퓨터에 개발자용 작업실 꾸미기

터미널로 파일·경로·권한을 다루고, Dockerfile로 Nginx 웹 서버를 이미지화한
뒤, 포트·바인드 마운트·볼륨의 동작을 실제 출력으로 검증한 프로젝트다.
마지막으로 Git 로컬 설정과 GitHub 원격 연결을 확인해 **누구나 같은 절차로
다시 실행할 수 있는 개발 워크스테이션**을 만드는 것이 목표다.

- 제출 저장소: [Zero-error123/codyssey](https://github.com/Zero-error123/codyssey)
- 이 과제 경로: [E1/01](https://github.com/Zero-error123/codyssey/tree/main/E1/01)
- 빠른 개념 복습: [10분 핵심 복습](docs/QUICK-STUDY.md)
- 멀티 컨테이너 해설: [WordPress + MariaDB](docs/WORDPRESS-COMPOSE.md)
- SSH push 가이드: [GitHub SSH 보너스](docs/GITHUB-SSH.md)
- 전체 원본 증거: [evidence/README.md](evidence/README.md)

> CLI·Docker·Git 검증, 브라우저 주소창 캡처, VS Code GitHub 연동,
> GitHub SSH 인증과 실제 push까지 필수·선택 산출물을 모두 완료했다. 전체
> 재현 절차와 증거 위치는 아래 체크리스트와
> [증거 자료 안내](evidence/README.md)에 정리했다.

## 1. 이 미션이 실제로 확인하려는 것

이 과제는 Docker 명령 몇 개를 외웠는지보다 다음 사고 흐름을 이해했는지
확인한다.

```text
터미널로 작업 공간 제어
        ↓
Dockerfile로 실행 환경을 이미지화
        ↓
같은 이미지에서 격리된 컨테이너 반복 생성
        ↓
포트로 요청 연결 · 마운트/볼륨으로 데이터 수명 분리
        ↓
로그와 접속 결과로 검증
        ↓
Git으로 기록 · GitHub로 공유
```

핵심 의도는 다섯 가지다.

1. **재현성**: “내 컴퓨터에서는 됨”이 아니라 같은 Dockerfile과 명령으로
   다른 사람도 같은 서비스를 실행한다.
2. **관심사 분리**: 이미지(설계도), 컨테이너(실행 인스턴스), 포트(외부
   연결), 볼륨(영속 데이터)을 서로 다른 개념으로 다룬다.
3. **수명 분리**: 컨테이너를 지워도 남아야 할 데이터는 컨테이너 밖의
   볼륨에 둔다.
4. **증거 중심 검증**: “성공한 것 같다”가 아니라 종료 코드, `curl`,
   `docker logs`, `docker stats`, 데이터 재조회로 성공을 확인한다.
5. **협업 가능성**: 실행 절차와 결과를 Git/GitHub에 남겨 평가자와
   팀원이 그대로 재현할 수 있게 한다.

## 2. 실행 환경

기본 실습은 2026-07-28에 처음 수행했고 2026-08-17에 전체 재검증했다.
WordPress 보너스는 2026-08-05에 구성하고 2026-08-17에 다시 점검했다.

| 항목 | 실제 환경 |
|---|---|
| OS | macOS 26.2 (Build 25C56, arm64) |
| Shell | zsh 5.9 |
| Terminal | iTerm.app |
| Docker CLI | 현재 29.7.2, 기본 실습 로그 작성 당시 29.6.2 |
| Docker Server | 28.5.1, Docker Desktop, `overlayfs` |
| Docker Compose | v2.40.3-desktop.1 |
| Git | 2.50.1 (Apple Git-155) |
| 기본 브랜치 | `main` |
| GitHub 저장소 | `PUBLIC`, SSH 원격 `origin`의 실제 push 및 공개 경로 확인 |
| VS Code | 1.133.0 (arm64), `Zero-error123` GitHub 로그인 및 `codyssey/main` 인식 |

서울캠퍼스처럼 `sudo` 사용이 제한된 환경에서는 Docker Desktop 대신
OrbStack을 실행해 Docker 엔진을 켤 수 있다. 엔진이 켜진 뒤 이 문서의
`docker build`, `docker run`, `docker ps` 같은 CLI 명령은 동일하다.
현재 Mac에서는 OrbStack 앱·`orb` 명령·OrbStack Docker context가 모두
발견되지 않았고, 활성 context는 Docker Desktop의 `desktop-linux`다.

환경 점검 원본은
[docker-lab.log](evidence/logs/docker-lab.log)와
[git-and-github.log](evidence/logs/git-and-github.log)에 있다.

```console
$ docker --version
Docker version 29.6.2, build dfc4efb1e2

$ docker info --format 'Server={{.ServerVersion}} Driver={{.Driver}} OS={{.OperatingSystem}} CPUs={{.NCPU}}'
Server=28.5.1 Driver=overlayfs OS=Docker Desktop CPUs=10

$ git --version
git version 2.50.1 (Apple Git-155)
```

## 3. 수행 체크리스트

| 상태 | 수행 항목 | 증거 |
|---|---|---|
| ✅ | 현재 위치·숨김 목록·이동·생성·복사·이름 변경·삭제·내용 확인·빈 파일 | [CLI 로그](evidence/logs/cli-and-permissions.log) |
| ✅ | 파일 1개와 디렉터리 1개의 권한 변경 전/후 | [권한 로그](evidence/logs/cli-and-permissions.log) |
| ✅ | Docker 버전과 데몬 점검 | [Docker 로그 § 시작](evidence/logs/docker-lab.log) |
| ✅ | `docker images`, `ps`, `ps -a`, `logs`, `stats`, `stop`, `start` | [Docker 로그](evidence/logs/docker-lab.log) |
| ✅ | `hello-world` 실행 | [Docker 로그 § 1](evidence/logs/docker-lab.log) |
| ✅ | Ubuntu 내부 명령 및 일회성/장기 실행 비교 | [Docker 로그 § 2](evidence/logs/docker-lab.log) |
| ✅ | 직접 작성한 Dockerfile로 커스텀 이미지 빌드 | [Dockerfile](Dockerfile) · [Docker 로그 § 3](evidence/logs/docker-lab.log) |
| ✅ | `8080:80`, `8081:80` 포트 매핑과 `curl` 성공 | [Docker 로그 § 3](evidence/logs/docker-lab.log) |
| ✅ | 주소창 `localhost:8080`이 보이는 브라우저 캡처 | [브라우저 접속 화면](evidence/screenshots/browser-localhost-8080.png) |
| ✅ | 바인드 마운트의 호스트 변경 전/후 반영 | [Docker 로그 § 4](evidence/logs/docker-lab.log) |
| ✅ | 컨테이너 삭제 전/후 Docker 볼륨 데이터 유지 | [Docker 로그 § 5](evidence/logs/docker-lab.log) |
| ✅ | Git 사용자 설정·기본 브랜치·GitHub 공개 원격 연결 | [Git/GitHub 로그](evidence/logs/git-and-github.log) |
| ✅ | VS Code 설치·GitHub 로그인·저장소 연동 캡처 | [VS Code GitHub 연동 화면](evidence/screenshots/vscode-github-connection.png) |
| ✅ | 프로젝트 commit/push 후 GitHub의 `E1/01` 경로 공개 확인 | [SSH push 로그](evidence/logs/github-ssh-push.log) · [공개 경로](https://github.com/Zero-error123/codyssey/tree/main/E1/01) |
| ✅ | 트러블슈팅 2건 이상 | [트러블슈팅](#11-트러블슈팅) |
| ✅ | **[보너스]** Compose 단일 서비스 `up`, `ps`, `logs`, `down` | [Compose 보너스 로그](evidence/logs/compose-bonus.log) |
| ✅ | **[보너스]** WordPress + MariaDB 멀티 컨테이너·내부 DNS·SQL 연결 | [멀티 컨테이너 로그](evidence/logs/wordpress-compose-lab.log) |
| ✅ | **[보너스]** Compose 컨테이너 교체 후 MariaDB 데이터 유지 | [멀티 컨테이너 로그 § 3~5](evidence/logs/wordpress-compose-lab.log) |
| ✅ | **[추가]** Makefile로 필수·Compose·검증 명령 관리 | [Makefile](Makefile) |
| ✅ | **[보너스]** GitHub SSH 인증·SSH 원격·SSH push | [SSH push 로그](evidence/logs/github-ssh-push.log) · [재현 가이드](docs/GITHUB-SSH.md) |

## 4. 프로젝트 구조

```text
E1/01/
├── Makefile                   # 반복 명령의 단일 진입점
├── .env.example              # 추적 가능한 환경 변수 이름 예시
├── Dockerfile                 # Nginx 기반 커스텀 이미지 설계
├── compose.yaml               # 선택 과제: 단일 웹 서비스 설정
├── compose.wordpress.yaml     # WordPress + MariaDB 멀티 컨테이너
├── nginx/
│   └── default.conf           # 라우팅, 보안 헤더, /health
├── site/
│   ├── index.html             # 웹 서버 콘텐츠
│   └── styles.css
├── scripts/
│   ├── cli-lab.sh             # CLI·권한 실습 및 로그 생성
│   ├── docker-lab.sh          # Docker 필수 실습 및 로그 생성
│   ├── git-lab.sh             # Git/GitHub 설정 점검 및 마스킹
│   ├── troubleshooting-lab.sh # 포트 충돌 재현과 해결
│   ├── compose-lab.sh         # Compose 선택 과제
│   ├── init-wordpress-env.sh  # 추적하지 않는 로컬 비밀번호 생성
│   ├── check-wordpress.sh     # HTTP·DNS·SQL 연결 확인
│   ├── wordpress-compose-lab.sh # 멀티 컨테이너·영속성 증거
│   └── verify.sh              # 최종 자동 검증
├── docs/
│   ├── QUICK-STUDY.md         # 10분 복습 노트
│   ├── WORDPRESS-COMPOSE.md   # 멀티 컨테이너 학습 가이드
│   └── GITHUB-SSH.md          # SSH 생성·등록·push 가이드
└── evidence/
    ├── logs/                  # 실제 명령과 출력
    └── screenshots/           # 제출 전 GUI 캡처 2개 추가
```

## 5. 재현 방법

저장소 루트에서 `E1/01`로 이동한다. Makefile이 전체 명령의 시작점이다.

```bash
cd E1/01
make help
make verify
```

필수 실습 스크립트를 각각 다시 실행하려면:

```bash
# 1) 터미널과 권한 실습
./scripts/cli-lab.sh

# 2) Git 설정·GitHub 원격 점검
./scripts/git-lab.sh

# 3) Docker 필수 실습 전체
./scripts/docker-lab.sh

# 4) 통제된 포트 충돌 실습
./scripts/troubleshooting-lab.sh

# 5) 선택 과제: Compose
./scripts/compose-lab.sh

# 6) 전체 자동 검증
./scripts/verify.sh
```

WordPress 멀티 컨테이너 보너스는 다음 네 명령이면 실행·검증·접속할 수
있다.

```bash
make wp-up
make wp-ps
make wp-check
make wp-open
```

`docker-lab.sh`는 `com.codyssey.project=e1-01` 라벨이 붙은 이 과제의
컨테이너만 정리한다. 완료 후 증거 확인을 위해 다음 두 리소스를 남긴다.

- 웹 컨테이너 `codyssey-e1-web-8080`
- 이름 있는 볼륨 `codyssey-e1-data`

## 6. 터미널 기본 조작과 경로

전체 81줄의 명령·출력은
[cli-and-permissions.log](evidence/logs/cli-and-permissions.log)에 있다.
홈 경로와 로컬 OS 사용자명은 공개 제출을 위해 마스킹했다.

```console
$ pwd
~/dev/codyssey/E1/01

$ ls -la
... Dockerfile
... compose.yaml
... docs
... evidence
... nginx
... scripts
... site

$ mkdir -p source/archive
$ printf 'terminal practice\n' > source/original.txt
$ cp source/original.txt source/copied.txt
$ mv source/copied.txt source/renamed.txt
$ touch source/empty.txt
$ cat source/original.txt
terminal practice
$ rm source/empty.txt
$ mkdir delete-me
$ rmdir delete-me
```

### 절대 경로와 상대 경로

- 절대 경로는 루트(`/`)부터 대상까지 전부 적는다.
  `/Users/<user>/dev/codyssey/E1/01/Dockerfile`은 어느 현재 위치에서도 같은
  파일을 가리킨다.
- 상대 경로는 현재 위치(`pwd`)에서 시작한다. `E1/01` 안의
  `site/index.html`은 현재 위치가 바뀌면 의미가 달라진다.
- `.`은 현재 디렉터리, `..`은 부모 디렉터리, `~`는 사용자 홈이다.

## 7. 파일과 디렉터리 권한

권한은 `user / group / other` 순서이며, 각 자리에서 `r=4`, `w=2`,
`x=1`을 더한다.

| 표기 | 계산 | 의미 |
|---|---|---|
| `644` | `6(4+2) / 4 / 4` | `rw-r--r--`: 소유자만 쓰고 모두 읽을 수 있음 |
| `755` | `7(4+2+1) / 5(4+1) / 5` | `rwxr-xr-x`: 소유자는 수정, 모두 실행·진입 가능 |

파일의 `x`는 실행 권한이다. 디렉터리의 `x`는 그 디렉터리에 들어가 내부
항목에 접근할 권한이다.

실제 변경 전/후 결과:

```console
# File: 600 -> 644
$ chmod 600 source/original.txt
$ stat -f '%Sp %OLp %N' source/original.txt
-rw------- 600 source/original.txt
$ chmod 644 source/original.txt
$ stat -f '%Sp %OLp %N' source/original.txt
-rw-r--r-- 644 source/original.txt

# Directory: 700 -> 755
$ chmod 700 source/archive
$ stat -f '%Sp %OLp %N' source/archive
drwx------ 700 source/archive
$ chmod 755 source/archive
$ stat -f '%Sp %OLp %N' source/archive
drwxr-xr-x 755 source/archive
```

macOS의 `stat` 옵션을 사용했다. Linux에서는 같은 숫자 확인을
`stat -c '%A %a %n' <path>`로 할 수 있다.

## 8. Docker 기본 운영과 컨테이너 수명

### 이미지와 hello-world

```console
$ docker pull hello-world
Status: Image is up to date for hello-world:latest

$ docker images hello-world
IMAGE                ID             DISK USAGE   CONTENT SIZE
hello-world:latest   c3cbe1cc1aa5       17.1kB         4.77kB

$ docker run --name codyssey-e1-hello hello-world
Hello from Docker!
This message shows that your installation appears to be working correctly.
```

`hello-world`의 주 프로세스가 메시지를 출력하고 정상 종료했기 때문에
`docker ps`에는 없고 `docker ps -a`에는 `Exited (0)`으로 관찰됐다.

### Ubuntu 일회성 실행과 `exec`

```console
$ docker run --name codyssey-e1-ubuntu-once ubuntu:24.04 \
    sh -lc 'echo "inside ubuntu"; pwd; ls -1 / | head -n 6'
inside ubuntu
/
bin
boot
dev
etc
home
lib

$ docker run -d --name codyssey-e1-ubuntu-daemon ubuntu:24.04 sleep infinity
$ docker exec codyssey-e1-ubuntu-daemon \
    sh -lc 'echo "docker exec starts an extra process"; ps -o pid,comm'
docker exec starts an extra process
  PID COMMAND
    1 sleep
    6 sh
   15 ps
```

- `docker attach`는 이미 실행 중인 **주 프로세스(PID 1)**의 표준
  입출력에 연결한다. 전달한 종료 신호가 주 프로세스에 영향을 줄 수 있다.
- `docker exec`는 컨테이너 안에 **별도 프로세스**를 만든다. 위 결과에서
  PID 1은 `sleep`, 확인용 셸과 `ps`는 별도 PID다. `exec` 셸이 끝나도
  PID 1이 살아 있어 컨테이너는 유지된다.
- `docker stop` 후에는 PID 1이 멈춰 컨테이너도 멈췄고,
  `docker start` 후 다시 `exec`가 성공했다.

### 로그와 리소스

```console
$ docker logs --tail 10 codyssey-e1-web-8080
... "GET / HTTP/1.1" 200 3933 "-" "curl/8.7.1" "-"

$ docker stats --no-stream codyssey-e1-web-8080 codyssey-e1-web-8081
CONTAINER ID   NAME                   CPU %   MEM USAGE / LIMIT
b2884f88dcb5   codyssey-e1-web-8080   0.00%   8.852MiB / 7.654GiB
76c171a3bc91   codyssey-e1-web-8081   0.00%   8.762MiB / 7.654GiB
```

컨테이너 ID와 사용량은 실행할 때마다 달라질 수 있으며 이것이 정상이다.

## 9. Dockerfile 기반 커스텀 이미지

### 선택한 베이스

정적 콘텐츠를 작고 단순하게 제공하기 위해 공식 `nginx:alpine` 이미지를
선택했다. 실습 당시 실제로 해석된 베이스 digest는
`sha256:4a73073bd557...a470c1752`이며 전체 값은
[빌드 로그](evidence/logs/docker-lab.log)에 있다.

`nginx:alpine` 태그는 앞으로 다른 이미지로 갱신될 수 있다. 실제 운영에서
비트 단위 재현성이 필요하다면 검증한 digest까지 고정한다.

### 커스텀한 내용과 목적

| 커스텀 포인트 | 파일 | 목적 |
|---|---|---|
| 정적 HTML/CSS 교체 | `site/` | 내가 만든 서비스 콘텐츠 제공 |
| `/health` 추가 | `nginx/default.conf` | 자동화 가능한 생존 확인 |
| 보안 응답 헤더 | `nginx/default.conf` | MIME 스니핑·프레임 삽입 위험 완화 |
| `sendfile off` | `nginx/default.conf` | Docker Desktop 바인드 마운트 변경을 안정적으로 관찰 |
| 이미지 메타데이터 | `Dockerfile`의 `LABEL` | 이미지 목적과 출처 설명 |
| Docker 헬스체크 | `Dockerfile`의 `HEALTHCHECK` | 실행 중과 실제 서비스 준비 상태 구분 |

직접 작성한 핵심 Dockerfile:

```dockerfile
FROM nginx:alpine

COPY nginx/default.conf /etc/nginx/conf.d/default.conf
COPY site/ /usr/share/nginx/html/

EXPOSE 80

HEALTHCHECK --interval=10s --timeout=3s --start-period=3s --retries=3 \
  CMD wget -qO- http://127.0.0.1/health || exit 1
```

빌드와 실행 결과:

```console
$ docker build -t codyssey-workshop-web:1.0 .
...
=> naming to docker.io/library/codyssey-workshop-web:1.0

$ docker images codyssey-workshop-web:1.0
IMAGE                       ID             DISK USAGE   CONTENT SIZE
codyssey-workshop-web:1.0   a2d3fdc76d18         92MB           26MB

$ docker run -d --name codyssey-e1-web-8080 \
    -p 8080:80 codyssey-workshop-web:1.0

$ docker inspect --format 'health={{.State.Health.Status}}' \
    codyssey-e1-web-8080
health=healthy
```

## 10. 포트, 바인드 마운트, 볼륨

### 포트 매핑

컨테이너의 네트워크는 호스트와 격리돼 있다. Nginx가 컨테이너 안의 80번
포트에서 기다려도 호스트 브라우저가 자동으로 연결되지는 않는다.

`-p 8080:80`은 **호스트 8080 → 컨테이너 80** 순서다.

```console
$ docker run -d --name codyssey-e1-web-8080 \
    -p 8080:80 codyssey-workshop-web:1.0
$ curl -fsS http://localhost:8080/health
ok
$ curl -fsS http://localhost:8080 | grep -o '<title>[^<]*</title>'
<title>Developer Workshop · Codyssey</title>

$ docker run -d --name codyssey-e1-web-8081 \
    -p 8081:80 codyssey-workshop-web:1.0
$ curl -fsS http://localhost:8081/health
ok
```

같은 이미지로 서로 다른 호스트 포트의 컨테이너 두 개를 만들어 재현성을
확인했다.

Playwright로 실제 페이지 URL과 제목을 확인하고, 브라우저 주소창의
`localhost:8080`과 응답 화면이 함께 보이도록 캡처했다.

![Nginx localhost 8080 페이지](evidence/screenshots/browser-localhost-8080.png)

### 바인드 마운트

바인드 마운트는 호스트의 특정 경로를 컨테이너 경로에 직접 연결한다.
개발 중 호스트 소스를 바꾸자 컨테이너를 다시 빌드하지 않아도 결과가
바뀌는지 확인했다.

```console
$ docker run -d --name codyssey-e1-bind -p 8085:80 \
    -v "$(pwd)/.lab/bind-site:/usr/share/nginx/html:ro" \
    codyssey-workshop-web:1.0

$ curl -fsS http://localhost:8085 | grep -o '<h1>[^<]*</h1>'
<h1>BEFORE: host version 1</h1>

$ printf '...AFTER!: host version 2...' > .lab/bind-site/index.html
$ sleep 1
$ curl -fsS http://localhost:8085 | grep -o '<h1>[^<]*</h1>'
<h1>AFTER!: host version 2</h1>
```

`:ro`는 컨테이너가 호스트 파일을 읽을 수만 있게 연결한다.

### Docker 볼륨 영속성

볼륨은 Docker가 관리하는 저장 공간이다. 첫 컨테이너에서 파일을 쓴 뒤
그 컨테이너를 삭제하고, 새 컨테이너에 같은 볼륨을 연결했다.

```console
$ docker volume create --label com.codyssey.project=e1-01 codyssey-e1-data
codyssey-e1-data

$ docker run -d --name codyssey-e1-volume-before \
    -v codyssey-e1-data:/data ubuntu:24.04 sleep infinity
$ docker exec codyssey-e1-volume-before \
    sh -lc 'printf "persistent workshop data\n" > /data/proof.txt && cat /data/proof.txt'
persistent workshop data

$ docker rm -f codyssey-e1-volume-before
codyssey-e1-volume-before

$ docker run -d --name codyssey-e1-volume-after \
    -v codyssey-e1-data:/data ubuntu:24.04 sleep infinity
$ docker exec codyssey-e1-volume-after cat /data/proof.txt
persistent workshop data
```

첫 컨테이너가 삭제됐는데도 새 컨테이너에서 같은 문자열을 읽었다. 따라서
데이터 수명은 컨테이너가 아니라 `codyssey-e1-data` 볼륨에 묶여 있다.

## 11. 트러블슈팅

### 사례 1 — 바인드 마운트 수정 직후 `curl: (18)`

**문제**

호스트의 `index.html`을 `BEFORE`에서 한 글자 짧은 `AFTER`로 즉시
덮어쓴 뒤 요청하자 새 `<h1>`은 보였지만 다음 오류로 명령이 실패했다.

```text
curl: (18) transfer closed with 1 bytes remaining to read
```

원자적 파일 교체를 시도했을 때는 순간적으로 `curl: (52) Empty reply from
server`도 관찰됐다.

**원인 가설**

변경 전후 파일 크기가 정확히 1바이트 달랐고, Docker Desktop의 호스트
파일 동기화와 Nginx `sendfile`/파일 메타데이터가 같은 순간에 갱신되지
않은 것으로 추정했다.

**확인**

- 응답 본문은 새 `AFTER` 값을 포함했다.
- 오류의 남은 길이는 실제 파일 길이 차이와 같은 1바이트였다.
- 일반 이미지 콘텐츠와 `/health`는 계속 정상이라 포트나 컨테이너 전체
  장애는 아니었다.

**해결**

- 실습용 Nginx 서버 블록에서 `sendfile off`를 적용했다.
- 변경 전후 테스트 문자열 길이를 같게 만들었다.
- Docker Desktop이 바인드 마운트 이벤트를 전달하도록 1초 후 확인했다.

그 결과 최종 로그에서 `BEFORE`와 `AFTER!`가 종료 코드 0으로 연속
확인됐다. 운영 환경이라면 파일 길이를 맞추는 방식이 아니라 개발 서버의
watch/reload, 재시도, 마운트 구현을 함께 점검해야 한다.

### 사례 2 — `port is already allocated`

**문제**

8080에서 증거용 컨테이너가 실행 중인 상태로 다른 컨테이너도
`-p 8080:80`에 연결해 실제 충돌을 재현했다.

```console
$ docker run --rm --name codyssey-e1-port-conflict \
    -p 8080:80 codyssey-workshop-web:1.0
docker: Error response from daemon: ... Bind for 0.0.0.0:8080 failed:
port is already allocated
exit status: 125
```

**원인 가설**

Docker 이미지나 Nginx 문제가 아니라 호스트 8080을 이미 다른 컨테이너가
점유했다고 판단했다.

**확인**

```console
$ docker ps --filter publish=8080 --format "table {{.Names}}\t{{.Ports}}"
NAMES                  PORTS
codyssey-e1-web-8080   0.0.0.0:8080->80/tcp, [::]:8080->80/tcp
```

**해결/대안**

기존 컨테이너를 증거용으로 유지해야 하므로 새 컨테이너의 호스트 포트를
8086으로 바꿨다.

```console
$ docker run -d --name codyssey-e1-port-8086 \
    -p 8086:80 codyssey-workshop-web:1.0
$ curl -fsS http://localhost:8086/health
ok
```

전체 출력은
[troubleshooting-port-conflict.log](evidence/logs/troubleshooting-port-conflict.log)에
있다.

### 사례 3 — VS Code의 `code` 명령을 찾지 못함

**문제**

```text
VS Code shell command `code` is not installed in PATH.
```

초기 점검 당시 `/Applications`와 Spotlight에서도 VS Code 앱을 찾지 못해
VS Code GitHub 로그인 GUI 증거를 만들 수 없었다.

**원인 가설과 확인**

단순 PATH 문제인지 앱 미설치인지 구분하기 위해 `command -v code`, 앱
폴더, 번들 식별자를 확인했다. 모두 결과가 없어 앱 미설치로 판단했다.

**해결과 결과**

VS Code 1.133.0 arm64를 설치하고 Git 루트 `codyssey`를 열었다. Accounts
메뉴에서 `Zero-error123`으로 GitHub 브라우저 인증을 완료했으며 Source
Control Graph에서 저장소와 `main` 브랜치를 확인했다. 공개 증거에서는
과제와 무관한 다른 계정명을 마스킹했다.

![VS Code GitHub 연동](evidence/screenshots/vscode-github-connection.png)

### 사례 4 — Docker Engine 무응답과 WordPress 500

**문제**

2026-08-17 재검증에서 `docker info`, `docker ps`, `docker logs`가 응답하지
않았고 WordPress는 `Database Error`와 HTTP 500을 반환했다. 정적 Nginx의
8080 응답은 잠시 유지됐지만 Docker Engine API는 사용할 수 없었다.

**원인 가설과 확인**

WordPress 설정 문제와 Docker Engine 교착을 구분하기 위해 Docker Desktop
Unix socket에 직접 `_ping`을 보냈다. 5초 동안 응답이 없었고 backend
로그에서 디스크 공간 부족 기록을 확인했다.

```console
$ curl --max-time 5 --unix-socket ~/.docker/run/docker.sock \
    http://localhost/_ping
curl: (28) Operation timed out after 5003 milliseconds with 0 bytes received

$ tail .../com.docker.backend.log
Failed to write to log file ...: no space left on device
```

**해결과 재검증**

실행 중인 다른 컨테이너의 중단 가능성을 먼저 확인하고 승인받은 뒤 Docker
Desktop을 재시작했다. 정상 종료도 backend를 기다리며 멈춰 Docker 앱 소유
프로세스만 종료하고 앱을 다시 실행했다. 이미지·볼륨을 지우는 `prune`은
사용하지 않았다.

재시작 뒤 Dockerfile 빌드, hello-world, Ubuntu, 8080/8081, 바인드 마운트,
볼륨 영속성을 모두 다시 수행했다. WordPress도 HTTP 200, `db` DNS 해석,
SQL `SELECT 1`까지 회복했고 마지막 `make verify`가 통과했다.

전체 핵심 출력은
[Docker Engine 복구 로그](evidence/logs/troubleshooting-docker-engine.log)에
있다.

## 12. Git과 GitHub

Git은 로컬 파일의 변경 이력·브랜치·커밋을 관리하는 프로그램이고,
GitHub는 Git 저장소를 원격으로 공유하며 리뷰·이슈·권한 등 협업 기능을
제공하는 플랫폼이다. 인터넷이 없어도 Git 커밋은 만들 수 있지만,
GitHub에 push하려면 네트워크와 인증이 필요하다.

실제 설정과 연결 확인:

```console
$ git config --global init.defaultBranch main

$ git config --list --show-origin
... user.name=<redacted>
... user.email=<redacted>
... init.defaultbranch=main
... remote.origin.url=git@github-zero-error:Zero-error123/codyssey.git

$ git branch --show-current
main

$ git ls-remote origin refs/heads/main
4109ba08b7a00ee19df1f10e8b5dd4d6c064935d  refs/heads/main

$ gh repo view --json nameWithOwner,url,visibility,defaultBranchRef
{"defaultBranch":"main","repository":"Zero-error123/codyssey",
 "url":"https://github.com/Zero-error123/codyssey","visibility":"PUBLIC"}
```

초기 GitHub CLI 계정에는 쓰기 권한이 없어서 403이 발생했다. 이후
`Zero-error123` 전용 SSH 키와 호스트 별칭을 설정하고 실제 `main` push와
공개 경로를 확인했다. 전체 결과는
[SSH push 로그](evidence/logs/github-ssh-push.log)에 있다. 이후 변경은 Git
루트에서 다른 과제 폴더가 섞이지 않도록 다음처럼 범위를 제한한다.

```bash
git status
git add E1/01
git diff --cached
git commit -m "docs(e1-01): update submission evidence"
git push origin main
```

## 13. 선택 과제 — Docker Compose

긴 `docker run` 옵션을 파일에 선언하면 실행 설정 자체가 문서와 버전 관리
대상이 된다. 이 프로젝트는 단일 서비스 기초와 실제 멀티 컨테이너 구성을
모두 검증했다.

전체 개념과 운영 순서는
[WordPress + MariaDB 학습 가이드](docs/WORDPRESS-COMPOSE.md)에 정리했다.

### 13-1. 단일 Nginx 서비스

[compose.yaml](compose.yaml)은 한 개의 웹 서비스를 정의하고 호스트 포트를
환경 변수로 분리한다.

```yaml
services:
  web:
    build:
      context: .
    image: codyssey-workshop-web:1.0
    ports:
      - "${HOST_PORT:-8082}:80"
```

실제 실행 결과:

```console
$ HOST_PORT=8082 docker compose up -d --build
Container codyssey-workshop-compose  Started

$ HOST_PORT=8082 docker compose ps
NAME                        STATUS                   PORTS
codyssey-workshop-compose   Up 5 seconds (healthy)   0.0.0.0:8082->80/tcp

$ curl -fsS http://localhost:8082/health
ok

$ HOST_PORT=8082 docker compose down
Container codyssey-workshop-compose  Removed
Network 01_default  Removed
```

`HOST_PORT`를 바꿔도 이미지와 코드는 바뀌지 않는다. 이것이 설정과 코드를
분리하는 가장 작은 예다.

### 13-2. WordPress + MariaDB 멀티 컨테이너

[compose.wordpress.yaml](compose.wordpress.yaml)은 다음 두 서비스를 만든다.

```text
브라우저 localhost:8088
          │
          ▼
wordpress:80 ── db:3306 ──▶ MariaDB
     │                         │
wordpress_data              db_data
```

- `wordpress`: Apache, PHP, WordPress 게시글·관리자 화면을 제공한다.
- `db`: 게시글, 사용자, 댓글, 사이트 설정을 MariaDB에 저장한다.
- `wordpress_data`: 업로드, 플러그인, 테마와 WordPress 파일을 보존한다.
- `db_data`: MariaDB 데이터 파일을 보존한다.

DB의 3306 포트는 호스트에 공개하지 않았다. WordPress만 Compose 내부
네트워크에서 `db:3306`으로 접근하며, 브라우저용 WordPress 포트만 로컬
호스트의 8088에 연결했다.

```yaml
services:
  db:
    image: mariadb:11.4
    volumes:
      - db_data:/var/lib/mysql

  wordpress:
    image: wordpress:apache
    environment:
      WORDPRESS_DB_HOST: db:3306
    ports:
      - "127.0.0.1:${WP_PORT:-8088}:80"
    volumes:
      - wordpress_data:/var/www/html
```

처음 실행할 때 `make wp-env`가 추적되지 않는 `.env.wordpress`를 만들며,
무작위 DB 비밀번호 두 개를 생성하고 권한을 `600`으로 제한한다. 실제 값은
로그에 출력되지 않는다.

```console
$ make wp-lab
...
$ docker compose --env-file .env.wordpress \
    -f compose.wordpress.yaml ps
NAME                             SERVICE     STATUS                    PORTS
codyssey-wordpress-db-1          db          Up (healthy)              3306/tcp
codyssey-wordpress-wordpress-1   wordpress   Up (healthy)              127.0.0.1:8088->80/tcp

$ curl -L http://localhost:8088/
status=200 final_url=http://localhost:8088/wp-admin/install.php
```

서비스명 DNS와 실제 SQL 연결도 WordPress 컨테이너 안에서 확인했다.

```console
service name db resolves to 172.23.0.2
wordpress -> db query result: 1
```

IP는 컨테이너를 다시 만들 때 달라질 수 있다. 코드에서는 IP를 저장하지
않고 안정적인 Compose 서비스명 `db`를 사용한다.

마지막으로 DB에 증거 데이터를 쓴 뒤 `docker compose down`으로 두
컨테이너와 네트워크를 제거하고 다시 생성했다.

```console
# 컨테이너 교체 전
id  note
1   survives compose down

# docker compose down → up 후
id  note
1   survives compose down
```

따라서 데이터는 이전 컨테이너가 아니라 `db_data` 볼륨에 저장됐음을
확인했다. 전체 실제 명령과 출력은
[wordpress-compose-lab.log](evidence/logs/wordpress-compose-lab.log)에 있다.

### 13-3. Makefile 운영 명령

```bash
make help          # 전체 명령 보기
make wp-up         # WordPress와 MariaDB 시작
make wp-ps         # 상태 확인
make wp-check      # HTTP, 내부 DNS, SQL 연결 확인
make wp-logs-once  # 최근 로그
make wp-down       # 컨테이너 제거, 볼륨 보존
```

게시글과 업로드까지 모두 삭제하고 처음부터 시작할 때만 확인 문자열과 함께
다음 명령을 사용한다.

```bash
make wp-destroy CONFIRM=destroy
```

최초 설치를 완료한 뒤 `http://localhost:8088`에서 WordPress 첫 게시글이
표시되는 것을 확인하고, 주소창과 페이지를 함께 캡처했다. 관리자
비밀번호와 이메일은 캡처하지 않았다.

![WordPress localhost 8088 페이지](evidence/screenshots/wordpress-localhost-8088.png)

## 14. 선택 과제 — GitHub SSH push

SSH는 토큰을 발급받는 방식이 아니라 로컬에서 **개인키/공개키 쌍**을
생성하는 방식이다. 개인키는 컴퓨터에만 두고 공개키만 GitHub에 등록한다.

GitHub UI는 필수가 아니다. GitHub CLI가 로그인된 상태라면 다음처럼
터미널에서 공개키를 등록할 수 있다.

```bash
gh ssh-key add ~/.ssh/id_ed25519_github_codyssey.pub \
  --type authentication \
  --title "mac-codyssey"
```

SSH 보너스의 완료 기준은 키 등록만이 아니다.

1. `ssh -T git@github.com` 또는 SSH 호스트 별칭으로 인증 성공
2. `origin`을 `git@github.com:Zero-error123/codyssey.git` 또는 별칭을 사용한
   같은 저장소 주소로 변경
3. `git remote -v`에서 SSH URL 확인
4. 실제 `git push origin main` 성공

이 컴퓨터는 여러 GitHub 계정을 사용하므로 `github-zero-error`라는
`~/.ssh/config` 호스트 별칭과 전용 키를 사용했다. 공개키 인증 결과가
`Zero-error123`임을 확인한 뒤 SSH 원격으로 실제 push했다.

```console
$ make ssh-test SSH_HOST=github-zero-error
Hi Zero-error123! You've successfully authenticated, but GitHub does not provide shell access.

$ git remote -v
origin  git@github-zero-error:Zero-error123/codyssey.git (fetch)
origin  git@github-zero-error:Zero-error123/codyssey.git (push)

$ git push origin main
To github-zero-error:Zero-error123/codyssey.git
   32183b3..ce7e144  main -> main
```

전체 실제 출력은 [SSH push 로그](evidence/logs/github-ssh-push.log)에 있다.
SSH URL로 별도 clone하는 것은 좋은 추가 확인이지만 필수는 아니다.

## 15. 검증 방법과 증거 위치

| 무엇을 검증했는가 | 핵심 명령 | 성공 기준 | 전체 결과 |
|---|---|---|---|
| 경로·파일 조작 | `pwd`, `ls -la`, `mkdir`, `cp`, `mv`, `rm`, `cat`, `touch` | 각 명령 후 목록/내용 일치 | [CLI 로그](evidence/logs/cli-and-permissions.log) |
| 권한 | `chmod`, `stat` | 파일 `600→644`, 디렉터리 `700→755` | [CLI 로그](evidence/logs/cli-and-permissions.log) |
| Docker 엔진 | `docker --version`, `docker info` | 클라이언트·서버 정보 출력 | [Docker 로그](evidence/logs/docker-lab.log) |
| 이미지 | `docker pull`, `docker build`, `docker images` | 이미지 목록에 태그 표시 | [Docker 로그](evidence/logs/docker-lab.log) |
| 컨테이너 | `run`, `ps`, `ps -a`, `stop`, `start`, `logs`, `stats` | 상태 전환·로그·자원 출력 | [Docker 로그](evidence/logs/docker-lab.log) |
| 포트 | `curl localhost:8080`, `curl localhost:8081` | `ok`, HTML title, HTTP 200 로그 | [Docker 로그](evidence/logs/docker-lab.log) |
| 바인드 마운트 | 호스트 파일 수정 후 `curl` | `BEFORE`가 `AFTER!`로 변경 | [Docker 로그](evidence/logs/docker-lab.log) |
| 볼륨 | 컨테이너 삭제 후 새 컨테이너에서 `cat` | 같은 문자열 출력 | [Docker 로그](evidence/logs/docker-lab.log) |
| GitHub | `git ls-remote`, `gh repo view` | main ref와 PUBLIC 저장소 확인 | [Git 로그](evidence/logs/git-and-github.log) |
| Compose | `compose up/ps/logs/down` | healthy 응답 후 정상 삭제 | [Compose 로그](evidence/logs/compose-bonus.log) |
| 멀티 컨테이너 | `make wp-lab`, WordPress 내부 `SELECT 1` | `db` DNS 해석과 SQL 결과 `1` | [WordPress 로그](evidence/logs/wordpress-compose-lab.log) |
| 멀티 컨테이너 영속성 | Compose `down/up` 전후 DB 조회 | 같은 `survives compose down` 행 | [WordPress 로그](evidence/logs/wordpress-compose-lab.log) |

자동 최종 검증:

```console
$ ./scripts/verify.sh
Checking required files...
Checking Compose configuration...
Checking Makefile entry points...
Checking custom image configuration...
Checking the running web container...
Checking the running WordPress multi-container stack...
Checking tracked files for private-key and token signatures...
Checking Git whitespace errors...
All automated checks passed.
```

## 16. 보안과 개인정보 보호

- 로그의 로컬 사용자명, 홈 경로, Git 이름·이메일, GitHub 로그인 ID,
  토큰과 토큰 권한은 마스킹했다.
- `.gitignore`에서 `.env`, `.env.wordpress`, 개인키·인증서 확장자와 임시
  실습 폴더를 제외했다. 실제 WordPress DB 비밀번호 파일은 권한 `600`이며
  로그에 값을 출력하지 않는다.
- Docker 로그는 이 과제 라벨의 컨테이너만 출력해 다른 프로젝트 이름을
  노출하지 않는다.
- 공개 전 `rg`로 알려진 이메일과 GitHub 토큰 패턴을 검사한다.
- 실제 토큰·비밀번호·개인키가 한 번이라도 커밋됐다면 단순히 최신 파일에서
  지우는 것으로 끝내지 않고, 해당 자격 증명을 폐기·재발급하고 Git
  히스토리에서도 제거해야 한다.

## 제출 전 2분 마무리

### 1. 브라우저 포트 접속 캡처

현재 컨테이너가 실행 중인지 먼저 확인한다.

```bash
docker ps --filter name=codyssey-e1-web-8080
curl -fsS http://localhost:8080/health
```

주소창의 `localhost:8080`과 페이지가 동시에 보이는 화면을
`evidence/screenshots/browser-localhost-8080.png`로 저장했으며, 위 포트
매핑 절에 첨부했다. 이 항목은 완료됐다.

### 2. VS Code GitHub 연동 캡처

VS Code Accounts 메뉴의 `Zero-error123 (GitHub)`, `codyssey` Source Control
Graph, `main` 브랜치가 한 화면에 보이도록 캡처했다. 과제와 무관한 다른
계정명과 상태표시줄 오류는 불투명 마스킹했으며 이메일·토큰·인증 코드는
포함하지 않았다.

![VS Code GitHub 연동 증거](evidence/screenshots/vscode-github-connection.png)

### 3. WordPress 멀티 컨테이너 보너스 캡처

```bash
make wp-ps
make wp-check
make wp-open
```

WordPress 최초 설정과 테스트 게시글 작성을 완료한 뒤 주소창의
`localhost:8088`과 게시글 화면이 같이 보이도록 캡처했다. `make wp-ps`
결과에서 `db`, `wordpress` 두 서비스가 모두 healthy인지는
[멀티 컨테이너 로그](evidence/logs/wordpress-compose-lab.log)에 기록했다.

```text
evidence/screenshots/wordpress-localhost-8088.png
```

### 4. GitHub SSH 보너스

[GitHub SSH 가이드](docs/GITHUB-SSH.md)에 따라 공개키 등록, `Zero-error123`
계정 인증 확인, SSH 원격 변경, 실제 push까지 완료했다. 결과는
[SSH push 로그](evidence/logs/github-ssh-push.log)에 기록했다.

### 5. 최종 검사와 push

```bash
make verify
git status
git add E1/01
git diff --cached
git commit -m "docs(e1-01): add VS Code GitHub evidence"
git push origin main
```

push 뒤
[GitHub의 E1/01 경로](https://github.com/Zero-error123/codyssey/tree/main/E1/01)를
시크릿 창에서 열어 README, 로그, 이미지가 모두 보이는지 확인한다.

## 정리 명령

평가용 확인이 끝난 뒤에만 실행한다.

```bash
# 이 과제의 실행 컨테이너 제거
docker container rm --force codyssey-e1-web-8080

# 아래 명령은 영속성 실습 데이터를 삭제하므로 정말 필요 없을 때만 실행
docker volume rm codyssey-e1-data
```
