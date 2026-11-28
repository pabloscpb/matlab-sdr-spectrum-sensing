function [autocor_metric,t, autocor_umbral] = m_autocorrelacion(iq,Fs,N)

% N=numero de bloques o ventanas que se van a analizar

% segmentacion temporal
num_windows = floor(length(iq)/N);
iq = iq(1:num_windows*N);
iq_mat = reshape(iq, N, num_windows);

max_des = 50;
autocor_metric = zeros(1,num_windows);

for k = 1:num_windows
    x = iq_mat(:,k);
    aurtoc = xcorr(x,max_des,'biased');
    R0 = aurtoc(max_des+1);     % lag = 0
    autocor_metric(k) = max(abs(aurtoc([1:max_des max_des+2:end]))) / abs(R0);
end

% umbral
R_noise = prctile(autocor_metric,10); % percentil 10 de la muestra
autocor_umbral = 2.5 * R_noise;

t = (0:num_windows-1)/1e3;

end