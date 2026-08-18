# 맥 연결 가이드 (esl-shopee-images)

맥에서 이 저장소를 받아 이미지를 관리·업로드하기 위한 설정 문서입니다.

---

## 1. 사전 준비

맥 터미널(`터미널.app` 또는 iTerm)에서 확인:

```bash
git --version          # 없으면 설치 안내가 자동으로 뜸
```

Homebrew가 없다면 (선택):

```bash
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
```

---

## 2. GitHub 인증 설정

### 방법 A — SSH 키 (권장, 한 번만 설정하면 비밀번호 불필요)

```bash
# 1) 키 생성 (이미 ~/.ssh/id_ed25519 가 있으면 건너뜀)
ssh-keygen -t ed25519 -C "ehdgnsdl333@gmail.com"
# Enter 3번 (기본 경로, 암호 없음)

# 2) ssh-agent 등록
eval "$(ssh-agent -s)"
ssh-add --apple-use-keychain ~/.ssh/id_ed25519

# 3) 공개키 복사
pbcopy < ~/.ssh/id_ed25519.pub
```

복사된 키를 GitHub → Settings → **SSH and GPG keys** → *New SSH key* 에 붙여넣고 저장.

연결 테스트:

```bash
ssh -T git@github.com     # "Hi ehdgnsdl333-oss!" 나오면 성공
```

### 방법 B — HTTPS + Personal Access Token

GitHub → Settings → Developer settings → **Personal access tokens (classic)** 에서
`repo` 권한 토큰 발급 후, clone 시 비밀번호 자리에 토큰을 입력합니다.

---

## 3. 저장소 클론

```bash
cd ~/Documents          # 원하는 위치로 변경 가능
```

SSH 방식:

```bash
git clone git@github.com:ehdgnsdl333-oss/esl-shopee-images.git
```

HTTPS 방식:

```bash
git clone https://github.com/ehdgnsdl333-oss/esl-shopee-images.git
```

```bash
cd esl-shopee-images
git config user.name  "ehdgnsdl333-oss"
git config user.email "ehdgnsdl333@gmail.com"
```

---

## 4. 이미지 추가 후 올리기

파인더에서 이미지를 폴더에 넣은 뒤:

```bash
cd ~/Documents/esl-shopee-images
git add .
git commit -m "Add new product images"
git push origin main
```

또는 아래 스크립트로 한 번에 처리:

```bash
./scripts/sync-images.sh ~/Desktop/새이미지폴더
```

---

## 5. 파일 이름 규칙

기존 파일들이 따르는 규칙입니다. 새 이미지도 동일하게 맞춰 주세요.

```
ESL-SNACK-<상품코드>-<번호>.jpg
```

| 구성 | 의미 | 예시 |
|---|---|---|
| `ESL-SNACK` | 고정 접두어 | `ESL-SNACK` |
| `<상품코드>` | 대문자 상품 식별자 (하이픈 허용) | `PEPERO-ORI`, `DIGET-CHOCO` |
| `<번호>` | 이미지 순번 (현재 1, 2, 4 사용 중) | `1` |

전체 예시: `ESL-SNACK-PEPERO-ORI-1.jpg`

---

## 6. 맥에서 Claude Code 쓰기 (선택)

터미널에서 이 저장소를 Claude와 함께 작업하려면:

```bash
# 설치 (택 1)
curl -fsSL https://claude.ai/install.sh | bash     # 네이티브 설치 스크립트
npm install -g @anthropic-ai/claude-code           # npm 사용 시

# 실행
cd ~/Documents/esl-shopee-images
claude
```

최초 실행 시 브라우저가 열리며 Claude 계정 로그인을 요청합니다.
로그인하면 이 웹 세션과 **같은 계정**을 쓰게 되어, 웹에서 만든 브랜치를 맥에서 바로 받아볼 수 있습니다.

```bash
git fetch origin
git checkout claude/mac-connection-jn4m1m
```

---

## 7. 자주 쓰는 명령

| 목적 | 명령 |
|---|---|
| 최신 내용 받기 | `git pull origin main` |
| 현재 상태 확인 | `git status` |
| 변경 취소 | `git checkout -- <파일명>` |
| 브랜치 목록 | `git branch -a` |
| 원격 주소 확인 | `git remote -v` |
