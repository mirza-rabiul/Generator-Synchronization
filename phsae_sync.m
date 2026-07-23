%% ============================================================
%  GENERATOR SYNCHRONIZATION SIMULATOR
%  Part-1 : Initialization
% =============================================================
clear;
close all;
clc;

%% ---------------- Parameters ----------------
A = 1;                      % Voltage amplitude
f1 = 50;                    % Generator-1 frequency (Hz)
f2_start = 25;              % Generator-2 initial frequency
f2_end   = 50;              % Final frequency
phase_start = deg2rad(90);  % Initial phase difference
phase_end   = 0;

cycle = 5;                  % Increased cycles so it goes a bit further after sync
N = 1500;                   % Increased animation points for smoother/longer run
T = cycle/f1;
t = linspace(0,T,N);

%% Empty arrays
Va1 = nan(size(t));
Vb1 = nan(size(t));
Vc1 = nan(size(t));
Va2 = nan(size(t));
Vb2 = nan(size(t));
Vc2 = nan(size(t));

%% ---------------- Figure Setup (Standard Fit for All Screens) ----------------
fig = figure('Color','w',...
             'Name','Generator Synchronization Simulator',...
             'NumberTitle','off',...
             'Units','pixels',...
             'Position',[60, 50, 1320, 680]);
drawnow;

%% ===========================
% Generator-1 (Top)
% ============================
ax1 = axes('Units','normalized','Position',[0.06 0.77 0.73 0.17]);
hold(ax1,'on')
g1r = plot(ax1,t,Va1,'r','LineWidth',1.8);
g1y = plot(ax1,t,Vb1,'g','LineWidth',1.8);
g1b = plot(ax1,t,Vc1,'b','LineWidth',1.8);
grid(ax1,'on')
axis(ax1,[0 T -1.3 1.3])
title(ax1,'Generator-1 Voltage Waveforms','FontSize',11,'FontWeight','bold')
ylabel(ax1,'Voltage (pu)')
set(ax1,'XTickLabel',[]);
legend(ax1,'Phase-R','Phase-Y','Phase-B','Location','eastoutside','Box','off')

%% ===========================
% Generator-2 (Middle-Top)
% ============================
ax2 = axes('Units','normalized','Position',[0.06 0.55 0.73 0.17]);
hold(ax2,'on')
g2r = plot(ax2,t,Va2,'r','LineWidth',1.8);
g2y = plot(ax2,t,Vb2,'g','LineWidth',1.8);
g2b = plot(ax2,t,Vc2,'b','LineWidth',1.8);
grid(ax2,'on')
axis(ax2,[0 T -1.3 1.3])
title(ax2,'Generator-2 Voltage Waveforms (Synchronizing)','FontSize',11,'FontWeight','bold')
ylabel(ax2,'Voltage (pu)')
set(ax2,'XTickLabel',[]);
legend(ax2,'Phase-R','Phase-Y','Phase-B','Location','eastoutside','Box','off')

%% ============================================================
% Part-2 : Phase Difference Subplots (Bottom Section)
% ============================================================
dR = nan(size(t));
dY = nan(size(t));
dB = nan(size(t));

% Phase R Difference
axR = axes('Units','normalized','Position',[0.06 0.37 0.73 0.10]);
hold(axR,'on')
hR = plot(axR,t,dR,'r','LineWidth',1.6);
grid(axR,'on')
axis(axR,[0 T -2.3 2.3])
ylabel(axR,'\DeltaR')
title(axR,'Phase Voltage Differences (\DeltaV = V1 - V2)','FontSize',10,'FontWeight','bold')
set(axR,'XTickLabel',[]);

% Phase Y Difference
axY = axes('Units','normalized','Position',[0.06 0.23 0.73 0.10]);
hold(axY,'on')
hY = plot(axY,t,dY,'g','LineWidth',1.6);
grid(axY,'on')
axis(axY,[0 T -2.3 2.3])
ylabel(axY,'\DeltaY')
set(axY,'XTickLabel',[]);

% Phase B Difference
axB = axes('Units','normalized','Position',[0.06 0.09 0.73 0.10]);
hold(axB,'on')
hB = plot(axB,t,dB,'b','LineWidth',1.6);
grid(axB,'on')
axis(axB,[0 T -2.3 2.3])
ylabel(axB,'\DeltaB')
xlabel(axB,'Time (s)')

%% ============================================================
% Status Panel (Right Side)
% ============================================================
txtStatus = annotation('textbox',...
    [0.81 0.09 0.17 0.85],...
    'String','',...
    'FontSize',10,...
    'FontWeight','bold',...
    'EdgeColor',[0.3 0.3 0.3],...
    'BackgroundColor',[0.97 0.97 0.97],...
    'FitBoxToText','off');

%% ============================================================
% Part-3 : Animation Loop
% ============================================================
for k = 1:N
    ratio = (k-1)/(N-1);
    
    % Frequency and phase approach logic extended smoothly
    if ratio <= 0.8
        f2 = f2_start + (f2_end - f2_start) * (ratio / 0.8);
        phase = phase_start * (1 - (ratio / 0.8));
    else
        % Locked / Synchronized state extended further ahead with same values
        f2 = f1;
        phase = phase_end;
    end
    
    % Waveform calculations
    Va1(k) = A*sin(2*pi*f1*t(k));
    Vb1(k) = A*sin(2*pi*f1*t(k)-2*pi/3);
    Vc1(k) = A*sin(2*pi*f1*t(k)+2*pi/3);
    
    Va2(k) = A*sin(2*pi*f2*t(k)+phase);
    Vb2(k) = A*sin(2*pi*f2*t(k)-2*pi/3+phase);
    Vc2(k) = A*sin(2*pi*f2*t(k)+2*pi/3+phase);
    
    % Phase Differences
    dR(k) = Va1(k) - Va2(k);
    dY(k) = Vb1(k) - Vb2(k);
    dB(k) = Vc1(k) - Vc2(k);
    
    % Update plots
    set(g1r,'YData',Va1); set(g1y,'YData',Vb1); set(g1b,'YData',Vc1);
    set(g2r,'YData',Va2); set(g2y,'YData',Vb2); set(g2b,'YData',Vc2);
    set(hR,'YData',dR);   set(hY,'YData',dY);   set(hB,'YData',dB);
    
    % Live Status Calculations
    slip = abs(f1-f2);
    phaseDeg = rad2deg(phase);
    
    if phaseDeg < 1 && slip < 0.02
        status = 'SYNCHRONIZED';
        breaker = 'CLOSED';
    else
        status = 'NOT SYNCHRONIZED';
        breaker = 'OPEN';
    end
    
    % Update Status Panel Text
    info = sprintf([...
        ' SYSTEM STATUS\n'...
        '-----------------------\n\n'...
        ' Generator-1:\n'...
        ' Freq: %.3f Hz\n\n'...
        ' Generator-2:\n'...
        ' Freq: %.3f Hz\n\n'...
        ' Slip Freq:\n %.3f Hz\n\n'...
        ' Phase Diff:\n %.2f°\n\n'...
        ' Breaker:\n [%s]\n\n'...
        ' Status:\n %s'],...
        f1, f2, slip, phaseDeg, breaker, status);
        
    set(txtStatus,'String',info);
    
    drawnow limitrate
    pause(0.01)
end