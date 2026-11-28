clear; close all; clc;

%% --- 1. CONFIGURACIÓN DEL ESCENARIO ---
seleccion_archivo = 2; 

lista_archivos = { ...
    'senal_AM_t_6s_fs_4MHz_sinRuido.dat', ...
    'senal_FM_t_6s_fs_4MHz_sinRuido.dat', ...
    'senal_QPSK_t_6s_fs_4MHz_sinRuido.dat', ... 
    'Ejercicio_t_6s_fs_4MHz_sinRuido.dat' ...
};

lista_Fc = [600e3, 2000e3, 3000e3, 2000e3]; 

filename = lista_archivos{seleccion_archivo};
Fc = lista_Fc(seleccion_archivo); 

fs = 4e6;
Nfft = 4096;
Pfa = 0.01;

SNR_list = [10, 0, -10];
L_list = [1, 3, 5, 7];

fprintf('=== INICIANDO ANÁLISIS ===\n');
fprintf('Archivo: %s\n', filename);

%% --- 2. CARGA DE SEÑAL ---
xs = load_bbfile(filename, 'uint8');
xs = xs(:);

%% [NUEVO] FIGURA EXTRA 1: ESPECTRO DE LA SEÑAL (PSD)
figure('Name','Espectro de la señal recibida','Color','w');
[pxx,f] = pwelch(xs, hamming(4096), [], [], fs, 'centered');
plot(f/1e6, 10*log10(pxx),'LineWidth',1.2);
grid on;
xlabel('Frecuencia (MHz)');
ylabel('PSD (dB/Hz)');
title('Espectro de la señal recibida');
xlim([-2 2]);
drawnow;

%% --- 3. BUCLE DE PROCESAMIENTO ---
for L = L_list
    
    if L == 1
        y_channel = xs;
        nom_canal = 'Canal Ideal (L=1)';
    else
        h = (randn(1,L) + 1j*randn(1,L))/sqrt(2*L);
        y_channel = filter(h, 1, xs);
        nom_canal = sprintf('Canal Rayleigh (L=%d)', L);
    end
    
    for SNRdB = SNR_list
        
        sig_power = mean(abs(y_channel).^2);
        noise_power = sig_power / (10^(SNRdB/10));
        noise = sqrt(noise_power/2) * ...
                (randn(size(y_channel)) + 1j*randn(size(y_channel)));
        x_rx = y_channel + noise;
        
        %% --- MÉTRICAS ---
        [met_energ, t_energ, umbral_energ] = m_energia(x_rx, Pfa, Nfft);
        [met_auto, t_auto, umbral_auto] = m_autocorrelacion(x_rx, fs, Nfft);
        [met_fase, t_fase, umbral_fase] = m_varianzaFase(x_rx, fs, Nfft);
        [met_ciclo, t_ciclo, umbral_ciclo] = m_cicloestacionaria(x_rx, fs, Fc, Nfft);
        
        %% --- FIGURA PRINCIPAL (4 MÉTRICAS) ---
        figure('Name', sprintf('%s - SNR %d dB', nom_canal, SNRdB),'Color','w');
        sgtitle(sprintf('%s | SNR = %d dB', nom_canal, SNRdB));
        
        subplot(4,1,1);
        plot(t_energ, met_energ,'b'); hold on;
        yline(umbral_energ,'r--','LineWidth',1.2);
        title('1. Energía'); grid on; xlim tight;
        
        subplot(4,1,2);
        plot(t_auto, met_auto,'k'); hold on;
        yline(umbral_auto,'r--','LineWidth',1.2);
        title('2. Autocorrelación'); grid on; xlim tight;
        
        subplot(4,1,3);
        plot(t_fase, met_fase,'m'); hold on;
        yline(umbral_fase,'r--','LineWidth',1.2);
        title('3. Varianza de Fase'); grid on; xlim tight;
        
        subplot(4,1,4);
        plot(t_ciclo, met_ciclo,'g'); hold on;
        yline(umbral_ciclo,'r--','LineWidth',1.2);
        title(sprintf('4. Cicloestacionariedad (Fc = %.1f MHz)',Fc/1e6));
        xlabel('Tiempo (s)'); grid on; xlim tight;
        
        %% [NUEVO] FIGURA EXTRA 2: ENERGÍA vs CICLOESTACIONARIEDAD
        figure('Name','Comparativa Energía vs Cicloestacionariedad','Color','w');
        
        subplot(2,1,1);
        plot(t_energ, met_energ,'b'); hold on;
        yline(umbral_energ,'r--','LineWidth',1.2);
        title('Detector de Energía');
        ylabel('Energía'); grid on; xlim tight;
        
        subplot(2,1,2);
        plot(t_ciclo, met_ciclo,'g'); hold on;
        yline(umbral_ciclo,'r--','LineWidth',1.2);
        title(sprintf('Cicloestacionariedad (Fc = %.1f MHz)',Fc/1e6));
        ylabel('Métrica cíclica');
        xlabel('Tiempo (s)'); grid on; xlim tight;
        
        drawnow;
    end
end

fprintf('=== PROCESO COMPLETADO ===\n');
