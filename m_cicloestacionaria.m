function [ciclo_metric,t, ciclo_umbral] = m_cicloestacionaria(iq,Fs,Fc,N)

% N=numero de bloques o ventanas que se van a analizar

% segmentacion temporal
num_windows = floor(length(iq)/N);
iq = iq(1:num_windows*N);
iq_mat = reshape(iq, N, num_windows);

% calculo de la funcion de autocorrelacion ciclica
alphas=2*Fc; % Fc es la frecuencia central de la señal
tau = 0;   % Retardo cero (óptimo para detección)

ciclo_metric = zeros(1,num_windows);

for k = 1:num_windows
    x = iq_mat(:,k);
    t = (0:N-1).' / Fs;
    
    caf_alpha = abs(mean( x .* conj(x) .* exp(-1j*2*pi*alphas*t) ));
    ciclo_metric(k) = max(caf_alpha);  % métrica de decisión
end

% umbral optimo
ciclo_noise = prctile(ciclo_metric,10);
ciclo_umbral = 4 * ciclo_noise;   % Factor empírico robusto
decision_cyclo = ciclo_metric > ciclo_umbral;

% representacion
t = (1:num_windows)/1e3;

end