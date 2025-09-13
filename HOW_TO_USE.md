# Martingale Bot 사용 안내서

이 문서는 Martingale Bot을 설정하고 실행하는 방법을 안내합니다.

## 사전 요구 사항

*   Python 3.8 이상이 설치되어 있어야 합니다.

## 1. 코드 위치 및 디렉토리 구조

이 저장소의 파일 구조는 현재 여러 디렉토리가 중첩되어 있어 복잡합니다. 실제 실행 코드는 다음 경로에 위치해 있습니다:

`martingale_bot/martingale_bot/martingale_bot/martingale_bot/`

터미널에서 다음 명령어를 사용하여 해당 디렉토리로 이동해주세요. 앞으로의 모든 명령어는 이 경로에서 실행해야 합니다.

```bash
cd martingale_bot/martingale_bot/martingale_bot/martingale_bot/
```

## 2. 의존성 설치

봇을 실행하기 위해 필요한 파이썬 라이브러리들을 설치해야 합니다.

`grvt-pysdk`와 `python-dotenv` 라이브러리가 필요합니다. `pip`을 사용하여 의존성을 설치합니다.

```bash
pip install grvt-pysdk python-dotenv
```

## 3. 환경 변수 설정

봇은 GRVT API 키와 같은 민감한 정보를 환경 변수를 통해 관리합니다. `.env.example` 파일을 복사하여 `.env` 파일을 생성해야 합니다.

`.env.example` 파일의 내용은 다음과 같습니다:
```
GRVT_API_KEY='YOUR_API_KEY_HERE'
GRVT_PRIVATE_KEY='YOUR_PRIVATE_KEY_HERE'
GRVT_TRADING_ACCOUNT_ID='YOUR_TRADING_ACCOUNT_ID_HERE'
GRVT_ENV='testnet'
```

다음 명령어를 사용하여 `.env` 파일을 생성하세요.
```bash
cp .env.example .env
```

그 후, 텍스트 편집기를 사용하여 `.env` 파일을 열고 `YOUR_API_KEY_HERE`, `YOUR_PRIVATE_KEY_HERE`, `YOUR_TRADING_ACCOUNT_ID_HERE` 값을 실제 GRVT API 정보로 수정해주세요. `GRVT_ENV`는 `testnet` 또는 `prod`로 설정할 수 있습니다.

## 4. 봇 실행하기

모든 설정이 완료되면, 다음 명령어로 봇을 실행할 수 있습니다.

```bash
python main.py
```

봇이 정상적으로 시작되면 터미널에 로그가 출력됩니다.

---

만약 문제가 발생하면, 위의 단계들이 올바르게 수행되었는지 다시 한 번 확인해주세요. 특히 `.env` 파일에 정확한 정보가 입력되었는지 확인하는 것이 중요합니다.
