function [fase_var,t,fase_umbral] = m_varianzaFase(iq,Fs,N)

% N=numero de bloques o ventanas que se van a analizar

% segmentacion temporal
num_windows = floor(length(iq)/N);
iq = iq(1:num_windows*N);
iq_mat = reshape(iq, N, num_windows);

fase_var = zeros(1,num_windows);

for k = 1:num_windows
    x = iq_mat(:,k);
    phi = unwrap(angle(x));
    dphi = diff(phi);
    fase_var(k) = var(dphi);
end

% umbral
fase_noise = prctile(fase_var,90);
fase_umbral = 0.6 * fase_noise;

t = (0:num_windows-1);

end