function [energia_metric,t, energia_umbral] = m_energia(iq,Pfa,N);

% N=numero de bloques o ventanas que se van a analizar

% segmentacion temporal
num_windows = floor(length(iq)/N);
iq = iq(1:num_windows*N);
iq_mat = reshape(iq, N, num_windows);

% estimacion de potencia de ruido
energia_metric = mean(abs(iq_mat).^2,1);
sigma2_w = prctile(energia_metric,10);  % estimación robusta
energia_umbral = sigma2_w * (1 + (qfuncinv(Pfa)/sqrt(N))); %umbral

decision_energy = energia_metric > energia_umbral;

t = (0:num_windows-1)/1e3;

end