clear; clc; close all;

%% ---------- PARAMETER ----------
N  = 50;          % jumlah partikel
L  = 100;         % domain [-L, L] x [-L, L]
DT = 0.1;         % langkah waktu
MAX_SPEED = 2;    % batas kecepatan (magnitude)

R_SEP   = 12;     % radius separation (tetangga yg terlalu dekat)
GAIN_SEP = 0.8;   % kekuatan separation (semakin besar, makin menjauh)
POW_SEP  = 2;     % bobot ~ 1 / r^POW_SEP  (1=r, 2=r^2)
EPS = 1e-9;       % untuk hindari div/0

%% ---------- INISIALISASI ----------
P = (2*L)*rand(N,2) - L;      % posisi awal
V = 2*rand(N,2) - 1;          % kecepatan awal acak

% batasi kecepatan awal
s = sqrt(sum(V.^2,2)); s(s==0) = 1;
V = V ./ s .* min(s, MAX_SPEED);

%% ---------- GRAFIK ----------
figure('Color','k');
ax = axes; hold(ax,'on'); axis(ax,'equal');
set(ax,'FontSize',14,'LineWidth',2,'Color',[1 1 1]);
xlim(ax,[-L L]); ylim(ax,[-L L]);
h = plot(P(:,1), P(:,2), 'o', 'MarkerSize',5, 'LineStyle','none', ...
    'MarkerFaceColor',[0.2 0.8 1], 'MarkerEdgeColor',[0 0.5 1]);
box on; grid on;
t_now = 0;
title(sprintf('Separation-only | t = %.1f s', t_now));

%% ---------- LOOP UTAMA ----------
while true
    V_new = zeros(N,2);
    t_now = t_now + DT;

    for i = 1:N
        % vektor posisi relatif ke semua partikel lain
        R = P - P(i,:);            % Nx2, R_ij = P_j - P_i

        % wrap toroidal -> ambil gambar terdekat
        R(R >  L) = R(R >  L) - 2*L;
        R(R < -L) = R(R < -L) + 2*L;

        d = sqrt(sum(R.^2,2));     % jarak ke semua partikel
        idx = (d > 0) & (d < R_SEP);   % tetangga yg terlalu dekat
        if any(idx)
            % vektor menjauh: -R_ij/||R_ij|| * (1/||R_ij||^POW_SEP)
            u = R(idx,:) ./ max(d(idx), EPS);                 % unit
            w = (1 ./ max(d(idx), EPS)).^POW_SEP;             % bobot
            sep_vec = -sum(u .* w, 1);                        % akumulasi
            V_sep = GAIN_SEP * sep_vec;                       % skala gain
        else
            V_sep = [0 0];
        end

        % update kecepatan sementara + clamp
        V_temp = V(i,:) + V_sep;
        sp = norm(V_temp);
        if sp > MAX_SPEED
            V_temp = V_temp * (MAX_SPEED/sp);
        end

        V_new(i,:) = V_temp - V(i,:);
    end

    % terapkan update & integrasi posisi
    V = V + V_new;
    P = P + V*DT;

    % wrap posisi ke domain
    P(P >  L) = P(P >  L) - 2*L;
    P(P < -L) = P(P < -L) + 2*L;

    % update plot
    set(h,'XData',P(:,1),'YData',P(:,2));
    title(sprintf('Separation-only | t = %.1f s', t_now));
    drawnow limitrate;   % tekan Ctrl+C untuk berhenti
end
