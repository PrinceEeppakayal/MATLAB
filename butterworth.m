% Design parameters
fs = 10000; % Sampling frequency (10 kHz)
fc = 3000; % Cutoff frequency (3 kHz)
N = 4;
Wc = [fc/(fs/2)];
% Design the Butterworth low-pass filter
[b,a] = butter(N,Wc,'low');
% Frequency response
[H,f] = freqz(b,a,512,fs);

% Plot the frequency response
figure;
plot(f,abs(H));
title('Frequency Response of 4th Order Butterworth Low Pass Filter');
xlabel('Frequency');
ylabel('Magnitude');
grid on;