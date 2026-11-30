# 강의 자료 공유 웹앱

강사가 텍스트(프롬프트), 이미지, PDF, 엑셀, 한글 파일을 올리면 학생들이 QR코드로 접속해 **복사 버튼 한 번으로 복사**하거나 **다운로드**하는 웹앱입니다. 설치가 필요 없고, 강사가 올리면 학생 화면에 실시간으로 나타납니다.

- 학생 화면: `https://taejin-ai.github.io/apps/?r=<방코드>` (QR코드로 접속)
- 강사 화면: `https://taejin-ai.github.io/apps/admin.html`

## 처음 한 번만 하는 설정

1. **Supabase 프로젝트 만들기** (무료): supabase.com → New project, 지역 Northeast Asia (Seoul)
2. **DB 설정**: 왼쪽 메뉴 SQL Editor → `supabase/setup.sql` 내용을 전부 붙여넣고 Run
3. **강사 계정 만들기**: Authentication → Users → Add user → Create new user (이메일, 비밀번호 입력, "Auto Confirm User" 체크)
4. **외부 가입 막기**: Authentication → Sign In / Providers → "Allow new users to sign up" 끄기
5. **config.js** 에 Project URL 과 anon(publishable) 키 입력

## 수업 진행

1. 강사 화면에서 로그인 → "방 만들기"
2. "QR 크게 보기"를 눌러 프로젝터에 띄우기
3. 텍스트나 파일을 올리면 학생 화면에 바로 나타남
4. 수업이 끝나면 "수업 종료 (방 닫기)"

## 보안

- QR 주소에는 추측할 수 없는 16자리 무작위 코드가 들어갑니다. 주소를 모르면 방에 들어올 수 없습니다.
- 학생은 보기, 복사, 다운로드만 할 수 있고, 올리기, 수정, 삭제는 강사 로그인이 필요합니다.
- 방을 닫으면 학생 화면에서 자료가 사라집니다. 이미 받은 파일 주소는 계속 열릴 수 있으니 민감한 개인정보는 올리지 마세요.

## 무료 요금제 한도 (Supabase Free)

- 동시 실시간 접속 200명, 파일 저장 1GB, 데이터 전송 월 5GB
- 10MB 파일을 100명이 받으면 약 1GB가 쓰입니다. 큰 파일은 꼭 필요한 것만 올리세요.
- 1주일 동안 사용이 없으면 프로젝트가 일시 정지되며, 대시보드에서 다시 켤 수 있습니다. 강의 전날 한 번 접속해 확인하세요.
