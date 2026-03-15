import numpy as np
import matplotlib.pyplot as plt
from scipy.signal import butter, lfilter

# Parameters
fs = 10000       # Sampling frequency
Tb = 0.1         # Bit duration
f0 = 50          # Frequency for bit '0'
f1 = 150         # Frequency for bit '1'
N = 10           # Number of bits
snr_db = 10      # Signal-to-noise ratio (dB)

# Generate random binary data
data = np.random.randint(0, 2, N)
print("Binary Input Data:", data)

# Time vector for one bit
t = np.arange(0, Tb, 1/fs)

# Generate carrier signal
carrier = np.cos(2 * np.pi * f0 * t)  # Using single carrier (f0)

# Create a single figure for all plots
plt.figure(figsize=(12, 12))

# Plot 1: Binary Input Data
plt.subplot(5, 1, 1)
plt.step(np.arange(N), data, where='mid', linewidth=2)
plt.ylim([-0.5, 1.5])
plt.title("Binary Input Data")
plt.xlabel("Bit Index")
plt.ylabel("Bit Value")
plt.grid(True)

# Plot 2: Carrier Signal
plt.subplot(5, 1, 2)
plt.plot(t, carrier)
plt.title("Carrier Signal (f0 = {} Hz)".format(f0))
plt.xlabel("Time (s)")
plt.ylabel("Amplitude")
plt.grid(True)

# Modulation
modulated_signal = np.array([])
for bit in data:
    current_carrier = np.cos(2 * np.pi * (f0 if bit == 0 else f1) * t)
    modulated_signal = np.concatenate((modulated_signal, current_carrier))

# Add AWGN
def add_awgn(signal, snr_db):
    power = np.mean(signal ** 2)
    snr_linear = 10 ** (snr_db / 10)
    noise_power = power / snr_linear
    noise = np.sqrt(noise_power) * np.random.randn(len(signal))
    return signal + noise

noisy_signal = add_awgn(modulated_signal, snr_db)

# Time vector for total signal
time_total = np.arange(0, N*Tb, 1/fs)

# Plot 3: Modulated Signal
plt.subplot(5, 1, 3)
plt.plot(time_total, modulated_signal)
plt.title("BFSK Modulated Signal")
plt.xlabel("Time (s)")
plt.ylabel("Amplitude")
plt.grid(True)

# Plot 4: Noisy Signal
plt.subplot(5, 1, 4)
plt.plot(time_total, noisy_signal, color='red')
plt.title("Received Signal with Noise (SNR = {} dB)".format(snr_db))
plt.xlabel("Time (s)")
plt.ylabel("Amplitude")
plt.grid(True)

# Bandpass filter design
def bandpass_filter(lowcut, highcut, fs, order=4):
    nyq = 0.5 * fs
    b, a = butter(order, [lowcut/nyq, highcut/nyq], btype='band')
    return b, a

b0, a0 = bandpass_filter(f0 - 10, f0 + 10, fs)
b1, a1 = bandpass_filter(f1 - 10, f1 + 10, fs)

# Demodulation
samples_per_bit = len(t)
demodulated = []

for i in range(N):
    segment = noisy_signal[i*samples_per_bit:(i+1)*samples_per_bit]
    
    y0 = lfilter(b0, a0, segment)
    y1 = lfilter(b1, a1, segment)
    
    E0 = np.sum(y0 ** 2)
    E1 = np.sum(y1 ** 2)
    
    bit = 1 if E1 > E0 else 0
    demodulated.append(bit)

print("Demodulated Output Data:", demodulated)

# Plot 5: Demodulated Output
plt.subplot(5, 1, 5)
plt.step(np.arange(N), demodulated, where='mid', linewidth=2, color='green')
plt.ylim([-0.5, 1.5])
plt.title("Demodulated Output Signal")
plt.xlabel("Bit Index")
plt.ylabel("Bit Value")
plt.grid(True)

# Adjust layout and show the combined figure
plt.tight_layout()
plt.show()

# Calculate Bit Error Rate
bit_errors = sum(data != demodulated)
ber = bit_errors / N
print(f"Number of bit errors: {bit_errors}")
print(f"Bit Error Rate (BER): {ber:.4f}")
