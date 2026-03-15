% Parameters
fc = 10;        % Carrier frequency in Hz
Rb = 1;         % Bit rate in bits per second
fs = 100;       % Sampling frequency in Hz
Tb = 1/Rb;      % Bit duration in seconds
t = 0:1/fs:Tb-1/fs; % Time vector for one bit

% Generate carrier signal
carrier = sqrt(2/Tb) * sin(2 * pi * fc * t);

% Generate random binary data
data = randi([0 1], 1, 10); % 10-bit random binary data

% Initialize ASK signal
ask_signal = [];

% Modulation
for i = 1:length(data)
    if data(i) == 1
        ask_signal = [ask_signal carrier];
    else
        ask_signal = [ask_signal zeros(1, length(t))];
    end
end

% Time vector for entire signal
t_total = 0:1/fs:Tb*length(data)-1/fs;

% Plotting
figure;
subplot(3,1,1);
stairs(0:Tb:Tb*length(data), [data data(end)], 'LineWidth', 2);
xlabel('Time (s)');
ylabel('Amplitude');
title('Binary Data');
grid on;

subplot(3,1,2);
plot(t_total, ask_signal, 'LineWidth', 2);
xlabel('Time (s)');
ylabel('Amplitude');
title('ASK Modulated Signal');
grid on;

% Demodulation
demod_data = [];
for i = 1:length(data)
    % Multiply received signal with carrier
    product = ask_signal((i-1)*length(t)+1:i*length(t)) .* carrier;
    % Integrate over bit period
    decision_stat = trapz(t, product);
    % Decision threshold at 0
    if decision_stat > 0
        demod_data = [demod_data 1];
    else
        demod_data = [demod_data 0];
    end
end

subplot(3,1,3);
stairs(0:Tb:Tb*length(demod_data), [demod_data demod_data(end)], 'LineWidth', 2);
xlabel('Time (s)');
ylabel('Amplitude');
title('Demodulated Data');
grid on;


