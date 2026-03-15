% Parameters
fs = 10000;  % Sampling frequency
Tb = 0.1;    % Bit duration
f0 = 50;     % Frequency for bit '0'
f1 = 150;    % Frequency for bit '1'
N = 10;      % Number of bits

% Generate random binary data
data = randi([0 1], 1, N);
disp('Original Data:');
disp(data);

% Time vector
t = 0:1/fs:Tb-1/fs;

% BFSK Modulation
modulated_signal = [];
for i = 1:N
    if data(i) == 0
        s = cos(2*pi*f0*t); % Frequency for '0'
    else
        s = cos(2*pi*f1*t); % Frequency for '1'
    end
    modulated_signal = [modulated_signal, s];
end

% Add noise
snr = 10; % Signal-to-noise ratio in dB
noisy_signal = awgn(modulated_signal, snr, 'measured');

% Time vector for plotting
t_total = 0:1/fs:(N*Tb)-1/fs;

% Plot Modulated Signal
figure;
subplot(3,1,1);
stairs((0:N-1)*Tb, data, 'LineWidth', 2); 
ylim([-0.5, 1.5]);
xlabel('Time (s)'); ylabel('Data Bits'); title('Binary Data');

subplot(3,1,2);
plot(t_total, modulated_signal, 'b');
xlabel('Time (s)'); ylabel('Amplitude'); title('BFSK Modulated Signal');

subplot(3,1,3);
plot(t_total, noisy_signal, 'r');
xlabel('Time (s)'); ylabel('Amplitude'); title('Received Signal with Noise');
% Create Bandpass Filters
bpFilt0 = designfilt('bandpassiir','FilterOrder',4, ...
         'HalfPowerFrequency1',f0-10,'HalfPowerFrequency2',f0+10, ...
         'SampleRate',fs);

bpFilt1 = designfilt('bandpassiir','FilterOrder',4, ...
         'HalfPowerFrequency1',f1-10,'HalfPowerFrequency2',f1+10, ...
         'SampleRate',fs);

% BFSK Demodulation with Filtering
demodulated_filtered = zeros(1, N);
for i = 1:N
    segment = noisy_signal((i-1)*length(t) + 1 : i*length(t));
    
    % Filter the segment with both bandpass filters
    y0 = filter(bpFilt0, segment);
    y1 = filter(bpFilt1, segment);
    
    % Compute signal energy
    E0 = sum(y0.^2);
    E1 = sum(y1.^2);
    
    % Decision
    if E1 > E0
        demodulated_filtered(i) = 1;
    else
        demodulated_filtered(i) = 0;
    end
end

disp('Demodulated Data with Filtering:');
disp(demodulated_filtered);

% Compare with original
bit_error_rate_filtered = sum(data ~= demodulated_filtered) / N;
fprintf('Filtered Bit Error Rate: %.4f\n', bit_error_rate_filtered);

%Filter Frequency Response 
fvtool(bpFilt0, bpFilt1);
legend('Filter for f0', 'Filter for f1');
