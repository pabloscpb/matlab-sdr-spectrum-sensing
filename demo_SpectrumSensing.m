% puebo metricas

% CARGA ARCHIVO
xs=load_bbfile('senal_AM_t_6s_fs_4MHz_sinRuido.dat','uint8');
Fs=4e6; %frecuencia de muestreo
Pfa=0.01;
Fc=2000; 

% Añadimos ruido AWGN
SNRdB=-5;
signal_power = mean(abs(xs).^2);
noise_power = signal_power / (10^(SNRdB/10));
noise_SNRdB = sqrt(noise_power/2) * ...
        (randn(size(xs)) + 1j*randn(size(xs)));
x_noisy = xs + noise_SNRdB;

% Representamos PSD
Nfft=4096; %1024 ; %2048; %2^11; %4096; %2^12 
[Pxx,F]=pwelch(x_noisy,hamming(Nfft),[],Nfft,Fs);
Fv=F/1e6; % escalado a MHz
figure; 
plot(Fv,10*log10(Pxx));
grid on


% métrica energía
[energia_metric,t, energia_umbral] = m_energia(x_noisy,Pfa,Nfft);

figure;
plot(t,energia_metric); yline(energia_umbral,'r--');
title('Métrica energia');
grid on;

