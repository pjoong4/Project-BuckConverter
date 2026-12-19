# Project-BuckConverter

MATLAB을 이용한 **DC-DC Buck 컨버터 Lead(PD) 전압 제어기 설계** 및 **PSIM 스위칭 시뮬레이션 검증** 프로젝트입니다.

입력 전압 `150 V`를 출력 전압 `100 V`로 강압하는 Buck 컨버터의 소신호 모델을 기반으로 주파수 영역 보상을 설계하고, 목표 교차 주파수 `3 kHz`에서 위상 여유 `60°` 이상을 확보한 뒤 PSIM 시뮬레이션으로 정상 동작을 검증했습니다.

---

본 프로젝트의 DC-DC Buck Converter 설계 과정과 Lead(PD) 보상기 설계 내용을 정리한 문서입니다.

<p align="center">
  <a href="https://raw.githubusercontent.com/pjoong4/Project-BuckConverter/main/paper/DC-DC_Buck_Converter_Design.pdf">
    📥 전체 설계 PDF 다운로드
  </a>
</p>

<p align="center">
  <a href="./paper/DC-DC_Buck_Converter_Design.pdf">
    <img src="./docs/figures/paper_preview.png" alt="DC-DC Buck Converter 설계 논문 미리보기" width="700" />
  </a>
</p>

---

## 설계 사양 및 결과

| 항목 | 기호 | 값 | 비고 |
| --- | --- | --- | --- |
| 입력 전압 | $V_{\text{in}}$ | `150 V` | DC 입력 |
| 목표 출력 전압 | $V_{\text{out}}$ | `100 V` | 정상상태 듀티비 $D = 2/3$ |
| 부하 저항 | $R$ | `5 Ω` | 정격 출력 `2 kW` / `20 A` |
| 인덕턴스 | $L$ | `8 mH` | LC 저역통과 필터 |
| 커패시턴스 | $C$ | `100 µF` | LC 저역통과 필터 |
| 스위칭 주파수 | $f_s$ | `30 kHz` | 목표 교차 주파수 $f_c = f_s / 10 = 3\text{ kHz}$ |
| 차단(공진) 주파수 | $f_0$ | `177.94 Hz` | 식 (8a), $\omega_0 = 1/\sqrt{LC}$ |
| 품질계수 / 감쇠비 | $Q$ / $\zeta$ | `0.559` / `0.894` | 식 (8b), 공진 피크 없음 |
| 보상 전 위상 여유 | $\text{PM}_u$ | `8.38°` | 교차 주파수 `2.18 kHz` |
| 목표 위상 여유 | $\text{PM}_{\text{target}}$ | `60°` 이상 | Lead(PD) 최대 위상 진상각 $\theta = 60^\circ$ |
| **보상 후 위상 여유** | **$\text{PM}_c$** | **`66.2°`** | 교차 주파수 `2.95 kHz` (≈ `3.0 kHz`) |
| 정상상태 출력 / 오차 | $V_{o,\text{ss}}$ / $e_{\text{ss}}$ | `98.68 V` / `1.32%` | 적분기 미포함(PD) 특성 |

---

## 제어기 설계 요약

- **개루프 전달함수 — 식 (1), (2)** ($V_M = 1$, $H = 1$ 조건에서 미보상 루프 이득은 $T_u(s) = G_{vd}(s)$ 적용)

  $$G_{vd}(s) = \frac{V}{D}\frac{1}{1 + \frac{L}{R}s + LCs^2} = \frac{150}{1 + 1.6 \times 10^{-3}s + 8 \times 10^{-7}s^2}$$

- **Lead(PD) 보상기 — 식 (4)~(6)** ($f_c = 3\text{ kHz}$, $\theta = 60^\circ$ 기준 계산값: $f_z = 803.8\text{ Hz}$, $f_p = 11.20\text{ kHz}$, $G_{c0} \approx 0.51$)

  $$G_c(s) = 0.5 \cdot \frac{1 + \frac{s}{5050}}{1 + \frac{s}{70346}}$$

  - `3 kHz`에서 **+60.0°** 위상 진상 및 **1.87배 (+5.42 dB)** 이득 제공

- **보상 루프 이득 및 폐루프 전달함수 — 식 (3), (7)**

  $$T(s) = G_c(s)\frac{1}{V_M}G_{vd}(s)H(s), \qquad T_{\text{closed}}(s) = \frac{T(s)}{1 + T(s)}$$

  - 폐루프 직류 이득 $T_{\text{closed}}(0) = 75/76 \approx 0.9868$
  - 폐루프 `-3 dB` 대역폭 약 `4.44 kHz`, 세 극점(`-6585`, `-24738`, `-41023 rad/s`) 모두 좌반면 실수축 위치

---

## 시뮬레이션 결과

### 1. MATLAB 보드 선도

| Fig. 4 — 개루프 전달함수 $G_{vd}(s)$ | Fig. 5 — Lead(PD) 보상기 $G_c(s)$ |
| :---: | :---: |
| <img src="./docs/figures/fig4_open_loop_gvd.png" alt="Open-loop Gvd Bode plot" width="400" /> | <img src="./docs/figures/fig5_lead_compensator.png" alt="Lead compensator Gc Bode plot" width="400" /> |
| DC 이득 `43.5 dB`, 위상 여유 `8.38°` | `3 kHz`에서 `+60°` 위상 진상 |

| Fig. 6 — 보상 후 루프 이득 $T(s)$ | Fig. 7 — Loop-gain(파랑) vs Closed-loop(주황) |
| :---: | :---: |
| <img src="./docs/figures/fig6_compensated_loop_gain.png" alt="Compensated loop gain T Bode plot" width="400" /> | <img src="./docs/figures/fig7_loop_vs_closed_loop.png" alt="Loop-gain vs Closed-loop Bode plot" width="400" /> |
| 약 `3.0 kHz`에서 위상 여유 `66.2°` 확보 | `3 kHz` 이하 `0 dB` 추종, 이상 고주파 감쇠 |

> **참고:** Fig. 7 상단의 `Close-Loop Pm = 134 deg (at 2.38e+03 Hz)`는 MATLAB에서 폐루프 전달함수 $T_{\text{closed}}(s)$에 `margin`을 적용한 표시값이며, 시스템의 실제 안정도 위상 여유는 루프 이득 $T(s)$ 기준인 **`66.2°`**(Fig. 6)입니다.

### 2. PSIM 스위칭 시뮬레이션

**Fig. 8 — PSIM Buck Converter Schematic**

<p align="center">
  <img src="./docs/figures/fig8_psim_schematic.png" alt="PSIM Buck converter schematic" width="700" />
</p>

<p align="center">
  <em>PSIM Buck 컨버터 및 Lead(PD) 보상기 회로 구성</em><br />
  <code>Vi = 150 V</code>, <code>Vref = 100 V</code>, <code>fs = 30 kHz</code>
</p>

**Fig. 9 — PSIM Output Voltage Waveform**

<p align="center">
  <img src="./docs/figures/fig9_psim_output_waveform.png" alt="PSIM output voltage waveform" width="700" />
</p>

<p align="center">
  <em>입력 전압 Vi(녹색) 및 출력 전압 Vo(적색) 과도 응답 파형</em><br />
  Simulation time: <code>0 ~ 10 ms</code>
</p>

- 기동 직후 약 `2 ms` 동안 완만하게 상승한 뒤 **오버슈트 및 진동 없이 `100 V` 부근(이론값 `98.68 V`)에 수렴**합니다.
- 초기 상승 속도가 제한되는 이유는 기동 직후 큰 오차로 인해 PWM 듀티가 최대값으로 포화되어 LC 필터가 허용하는 최대 속도로 충전되기 때문입니다.

---

## 폴더 구조

```text
Project-BuckConverter/
├── matlab/
│   └── buck_converter_design.m         # 전달함수 및 보상기 설계 스크립트 (Fig. 4~7 주석 포함)
├── psim/
│   └── buck_converter.psimsch          # Altair PSIM 23.1 스위칭 시뮬레이션 회로
├── paper/
│   └── DC-DC_Buck_Converter_Design.pdf # 설계 논문 (PDF, Fig. 5 표기 수정 반영)
├── docs/
│   └── figures/                        # 논문 미리보기 및 수록 보드 선도·PSIM 파형 이미지
├── .gitignore
└── README.md
```

---

## 실행 방법

### MATLAB

- **필요 환경:** MATLAB + **Control System Toolbox** (`tf`, `margin`, `bodeplot`, `evalfr`, `minreal`)
- [`matlab/buck_converter_design.m`](./matlab/buck_converter_design.m)을 실행하면 논문 식 (1)~(8)의 모든 파라미터와 전달함수가 계산됩니다.
- 파일 하단 `논문 보드 선도` 섹션의 `Fig. 4 ~ Fig. 7` 블록은 기본적으로 주석 처리되어 있습니다. 확인하려는 그래프 블록의 주석을 해제한 뒤 실행하면 논문과 동일한 형식의 보드 선도가 출력됩니다.

### PSIM

- **필요 환경:** Altair PSIM 23.1 이상
- [`psim/buck_converter.psimsch`](./psim/buck_converter.psimsch)를 열어 시뮬레이션을 실행하면 Fig. 9의 `Vi`, `Vo` 파형을 재현할 수 있습니다.

---

## 한계점 및 향후 개선 방향

- Lead(PD) 보상기는 적분기가 없어 직류 루프 이득이 유한($T(0) = 75$)하므로, 약 **`1.32%` (`1.32 V`)의 정상상태 오차**가 발생합니다.
- 향후 적분 동작을 추가한 **PI / PID (또는 Type-III) 보상기**로 확장하면 위상 여유를 유지하면서 정상상태 오차를 `0%`로 제거할 수 있습니다.

---

## References

1. R. W. Erickson and D. Maksimović, *Fundamentals of Power Electronics II* (H. B. Shin & S. K. Jeong, Trans.), GS Intervision, 2009.
2. K. Y. Lee, *Analysis of Control Systems: Analysis of Converter Transfer Functions*, Gyeongsang National University.
3. K. Y. Lee, *Analysis of Control Systems: Controller Design*, Gyeongsang National University.
4. V. Vorperian, R. Tymerski, and F. C. Lee, "Equivalent Circuit Models for Resonant and PWM Switches," *IEEE Trans. Power Electron.*, vol. 4, no. 2, pp. 205–214, Apr. 1989.
