# GitHub SSH push 보너스 가이드

## 완료 기준

SSH 보너스는 키를 만들거나 GitHub 설정 화면에 등록하는 것으로 끝나지
않는다. 다음 네 가지가 모두 확인되어야 한다.

1. GitHub 계정에 SSH **공개키** 등록
2. `ssh -T git@github.com` 인증 성공
3. 저장소 `origin`이 `git@github.com:...` 형태
4. `git push origin main` 실제 성공

SSH URL로 새로 clone하는 것은 추가 증거일 뿐 필수는 아니다.

## SSH 키는 토큰이 아니다

```text
개인키: ~/.ssh/<key-name>       내 컴퓨터에만 보관
공개키: ~/.ssh/<key-name>.pub   GitHub에 등록 가능
```

개인키는 README, Git, Slack, 캡처, GitHub 설정에 절대 올리지 않는다.
공개키 내용도 과제 증거에 굳이 노출할 필요는 없다.

## 1. 기존 키 확인

새 키를 만들기 전에 기존 파일과 ssh-agent 상태를 확인한다.

```bash
ls -al ~/.ssh
make ssh-status
```

`id_ed25519` 같은 기존 키를 덮어쓰지 않는다. 과제 전용 키를 새로 만든다면
구분 가능한 이름을 사용한다.

## 2. 과제용 키 생성과 macOS 키체인 등록

이메일은 키를 구분하는 주석일 뿐이며 공개 로그에서는 마스킹한다.

```bash
ssh-keygen -t ed25519 \
  -C "<GitHub 이메일>" \
  -f ~/.ssh/id_ed25519_github_codyssey
```

가능하면 안전한 passphrase를 설정한다. 이어서:

```bash
eval "$(ssh-agent -s)"
ssh-add --apple-use-keychain ~/.ssh/id_ed25519_github_codyssey
```

`~/.ssh/config`에 다음을 추가하면 GitHub 연결 시 이 키를 사용할 수 있다.
이미 `Host github.com` 블록이 있다면 중복으로 만들지 말고 합친다.

```sshconfig
Host github.com
  HostName github.com
  User git
  AddKeysToAgent yes
  UseKeychain yes
  IdentityFile ~/.ssh/id_ed25519_github_codyssey
```

## 3. 공개키를 GitHub에 등록하는 두 방법

### 방법 A: GitHub 웹 UI

```text
GitHub → Settings → SSH and GPG keys → New SSH key
Key type: Authentication Key
```

macOS에서 공개키 복사:

```bash
pbcopy < ~/.ssh/id_ed25519_github_codyssey.pub
```

### 방법 B: 터미널만 사용

GitHub CLI가 로그인된 상태라면 UI를 열지 않아도 된다.

```bash
gh auth status
gh ssh-key add ~/.ssh/id_ed25519_github_codyssey.pub \
  --type authentication \
  --title "mac-codyssey"
gh ssh-key list
```

키 등록은 GitHub 계정의 외부 상태를 변경하므로 위 명령은 본인이 공개키와
로그인 계정을 확인한 뒤 실행한다.

## 4. SSH 인증 확인

```bash
make ssh-test
```

한 컴퓨터에서 여러 GitHub 계정을 사용해 `~/.ssh/config`에 전용 호스트
별칭을 만들었다면 해당 별칭을 전달한다.

```bash
make ssh-test SSH_HOST=github-zero-error
```

또는 직접 실행한다.

```bash
ssh -T git@github.com
```

성공 메시지는 다음 형태다.

```text
Hi <username>! You've successfully authenticated,
but GitHub does not provide shell access.
```

GitHub가 일반 셸을 제공하지 않기 때문에 성공 메시지와 함께 종료 코드
`1`이 나오는 것은 정상이다. `Permission denied (publickey)`는 실패다.

반환된 계정이 `Zero-error123/codyssey`에 push 권한을 가진 계정인지 반드시
확인한다.

## 5. 현재 원격을 HTTPS에서 SSH로 변경

이 프로젝트의 Git 루트는 `E1/01`이 아니라 상위 `codyssey`다. 따라서 다음
변경은 전체 `codyssey` 저장소에 적용된다.

```bash
git remote -v
make ssh-use
```

여러 계정용 호스트 별칭을 사용할 때는 다음과 같이 실행한다.

```bash
make ssh-use SSH_HOST=github-zero-error
```

`make ssh-use`는 내부적으로 다음을 실행한다.

```bash
git remote set-url origin git@github.com:Zero-error123/codyssey.git
git remote -v
```

읽기 연결을 먼저 검증한다.

```bash
git ls-remote origin HEAD
```

## 6. 실제 SSH push

변경 내용을 검토한 다음 커밋하고 push한다.

```bash
git status
git add .
git diff --cached
git commit -m "feat: add WordPress multi-container lab"
git push origin main
```

증거에는 다음을 기록한다.

```console
$ ssh -T git@github.com
Hi <masked-user>! You've successfully authenticated...

$ git remote -v
origin  git@github.com:Zero-error123/codyssey.git (fetch)
origin  git@github.com:Zero-error123/codyssey.git (push)

$ git push origin main
...
main -> main
```

사용자명은 마스킹해도 되고, 개인키·passphrase·인증 코드는 절대 기록하지
않는다.

## HTTPS로 되돌리기

```bash
git remote set-url origin https://github.com/Zero-error123/codyssey.git
git remote -v
```

## 공식 참고 문서

- [기존 SSH 키 확인](https://docs.github.com/en/authentication/connecting-to-github-with-ssh/checking-for-existing-ssh-keys)
- [SSH 키 생성과 ssh-agent 등록](https://docs.github.com/en/authentication/connecting-to-github-with-ssh/generating-a-new-ssh-key-and-adding-it-to-the-ssh-agent?platform=mac)
- [GitHub 계정에 공개키 등록](https://docs.github.com/en/authentication/connecting-to-github-with-ssh/adding-a-new-ssh-key-to-your-github-account?tool=webui)
- [SSH 연결 테스트](https://docs.github.com/en/authentication/connecting-to-github-with-ssh/testing-your-ssh-connection)
- [Git 원격 URL을 SSH로 변경](https://docs.github.com/en/get-started/git-basics/managing-remote-repositories)
