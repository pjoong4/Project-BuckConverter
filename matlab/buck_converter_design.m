%% DC-DC Buck 컨버터 전압제어기 설계 (Control System Toolbox 필요)
clear; clc; close all;

%% 회로 파라미터 (TABLE I)
Vin  = 150;     % 입력 전압 [V]
Vout = 100;     % 출력 전압 [V]
R    = 5;       % 부하 저항 [ohm]
L    = 8e-3;    % 인덕턴스 [H]
C    = 100e-6;  % 커패시턴스 [F]
fs   = 30e3;    % 스위칭 주파수 [Hz]
VM   = 1;       % PWM 캐리어 최대값
H    = 1;       % 센서 이득

%% 동작점 및 LC 필터 특성값 - 논문 식 (8)
D  = Vout / Vin;            % 듀티 사이클
w0 = 1 / sqrt(L * C);       % 공진 각주파수 [rad/s]
f0 = w0 / (2 * pi);         % 차단 주파수 [Hz], 식 (8a)
Q  = R * sqrt(C / L);       % 품질계수, 식 (8b)

%% Open-loop 전달함수 Gvd(s) - 논문 식 (1), (2)
s   = tf('s');
Gvd = (Vout / D) / (1 + (L / R) * s + L * C * s^2);

%% 보상 전 루프 이득 Tu(s) - 논문 식 (3) (Gc = 1)
Tu = (1 / VM) * Gvd * H;
[~, PMu, ~, Wcu] = margin(Tu);
fcu = Wcu / (2 * pi);

%% Lead(PD) 보상기 Gc(s) 설계 - 논문 식 (4)~(6)
fc       = fs / 10;                                             % 목표 교차 주파수 [Hz]
theta    = 60;                                                  % 최대 위상 진상각 [deg]
fz       = fc * sqrt((1 - sind(theta)) / (1 + sind(theta)));    % 식 (5a)
fp       = fc * sqrt((1 + sind(theta)) / (1 - sind(theta)));    % 식 (5a)
Gc0_calc = sqrt(fz / fp) / abs(evalfr(Tu, 1j * 2 * pi * fc));   % 식 (5b)

% 논문 적용값 - 식 (6)
Gc0 = 0.5;
Wz  = 5050;     % [rad/s] (fz = 803.8 Hz)
Wp  = 70346;    % [rad/s] (fp = 11.2 kHz)
Gc  = Gc0 * (1 + s / Wz) / (1 + s / Wp);

%% 보상 후 루프 이득 T(s) 및 폐루프 전달함수 Tclose(s) - 논문 식 (3), (7)
T = Gc * (1 / VM) * Gvd * H;
[~, PMc, ~, Wcc] = margin(T);
fcc = Wcc / (2 * pi);

Tclose = minreal(T / (1 + T));  % 식 (7)
[~, PMcl, ~, Wccl] = margin(Tclose);
fccl = Wccl / (2 * pi);

%% 논문 보드 선도 (확인하려는 그래프의 주석을 해제하여 실행)
opts = bodeoptions;
opts.FreqUnits     = 'Hz';
opts.PhaseWrapping = 'off';

% % Fig. 4: Open-loop 전달함수 Gvd(s)
% opts.Grid = 'on';
% opts.Title.String = {'Bode Diagram', sprintf('f0=%.0fHz, Pm = %.2f deg (at %.2e Hz)', f0, PMu, fcu)};
% figure('Name', 'Fig. 4');
% h = bodeplot(Gvd, {2*pi*1, 2*pi*1e4}, opts);
% showCharacteristic(h, 'MinimumStabilityMargins');

% % Fig. 5: Lead(PD) 보상기 Gc(s)
% opts.Grid = 'off';
% opts.Title.String = {'Bode Diagram', sprintf('Gain = %.1f, fz = %.1f (Hz), fp = %.1f (kHz)', Gc0, fz, fp/1e3)};
% figure('Name', 'Fig. 5');
% bodeplot(Gc, {2*pi*10, 2*pi*1e6}, opts);

% % Fig. 6: 보상 후 루프 이득 T(s)
% opts.Grid = 'on';
% opts.Title.String = {'Bode Diagram', sprintf('f0 = %.0f Hz, Pm = %.1f deg (at %.1e Hz)', f0, PMc, fcc)};
% figure('Name', 'Fig. 6');
% h = bodeplot(T, {2*pi*1, 2*pi*1e6}, opts);
% showCharacteristic(h, 'MinimumStabilityMargins');

% % Fig. 7: Loop-gain(Blue) vs Closed-loop(Red)
% opts.Grid = 'off';
% opts.Title.String = {'Bode Diagram', sprintf('Close-Loop Pm = %.0f deg (at %.2e Hz)', PMcl, fccl)};
% figure('Name', 'Fig. 7');
% bodeplot(T, Tclose, {2*pi*1, 2*pi*1e6}, opts);
