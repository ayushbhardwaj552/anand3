clc;
clear;
close();

// ===================================================
//        BPSK CONSTELLATION + AWGN + BER CODE
// ===================================================

// ---------------------------------------------------
// 1. PARAMETERS
// ---------------------------------------------------
N = 1000;                     // Number of BPSK symbols for constellation plots
EbN0_dB = 0:2:20;             // SNR range (in dB) for BER simulation
BER_sim = zeros(1, length(EbN0_dB));  // To store simulated BER values

// ---------------------------------------------------
// 2. GENERATE RANDOM BITS FOR CONSTELLATION PLOT
// ---------------------------------------------------
bits = grand(1, N, "uin", 0, 1);  // Random bits (0 or 1)

// BPSK Modulation: 0 → -1, 1 → +1
tx_symbols = 2*bits - 1;

// ---------------------------------------------------
// 3. ADD AWGN NOISE FOR CONSTELLATION PLOT
// ---------------------------------------------------
SNR_linear_plot = 10^(10/10);   // Convert 10 dB SNR to linear value
N0_plot = 1 / SNR_linear_plot;  // Noise spectral density (EB=1 assumption)

// Generate real Gaussian noise using "grand" (Correct method)
noise = sqrt(N0_plot/2) * grand(1, N, "nor", 0, 1);

// BPSK + AWGN
rx_symbols = tx_symbols + noise;

// ---------------------------------------------------
// 4. PLOT CONSTELLATION (3 SUBPLOTS)
// ---------------------------------------------------
figure();

// ---- Subplot 1: Ideal BPSK ------------------------
subplot(1,3,1);
plot(tx_symbols, zeros(1,N), 'b.');
xlabel("Amplitude");
ylabel("0");
title("BPSK (No Noise)");
a = gca();
a.data_bounds = [-2 -1; 2 1];

// ---- Subplot 2: AWGN Noise Only -------------------
subplot(1,3,2);
plot(noise, zeros(1,N), 'g.');
xlabel("Noise Amplitude");
ylabel("0");
title("AWGN Samples");
a = gca();
a.data_bounds = [-2 -1; 2 1];

// ---- Subplot 3: BPSK + AWGN ------------------------
subplot(1,3,3);
plot(rx_symbols, zeros(1,N), 'm.');
xlabel("Amplitude");
ylabel("0");
title("BPSK with AWGN");
a = gca();
a.data_bounds = [-2 -1; 2 1];

// ===================================================
// 5. BER SIMULATION FOR DIFFERENT Eb/N0
// ===================================================
N_ber = 100000;                        // Number of bits for BER calculation
bits_ber = grand(1, N_ber, "uin", 0, 1);  // Random bits
tx_ber = 2*bits_ber - 1;                  // BPSK modulation

// Loop over every SNR value
for k = 1:length(EbN0_dB)

    EbN0 = 10^(EbN0_dB(k)/10);    // Convert dB to linear
    N0 = 1 / EbN0;                // Noise spectral density

    // Generate correct Gaussian noise
    noise_ber = sqrt(N0/2) * grand(1, N_ber, "nor", 0, 1);

    // Add noise to BPSK
    rx_ber = tx_ber + noise_ber;

    // Hard decision (threshold = 0)
    rx_bits = rx_ber >= 0;

    // Count bit errors
    // Count how many bits in rx_bits are not equal to the corresponding bits in bits_ber.
    errors = sum(rx_bits <> bits_ber);

    // BER = errors / total bits
    BER_sim(k) = errors / N_ber;
end

// ---------------------------------------------------
// 6. THEORETICAL BER FOR BPSK
// ---------------------------------------------------
BER_theory = 0.5 * erfc( sqrt(10.^(EbN0_dB/10)) );

// ---------------------------------------------------
// 7. PLOT BER vs SNR
// ---------------------------------------------------
figure();

semilogy(EbN0_dB, BER_sim, 'b-o', 'thickness', 2);     // Simulated BER
hold on;
semilogy(EbN0_dB, BER_theory, 'r-*', 'thickness', 2);  // Theoretical BER

xlabel("Eb/N0 (dB)");
ylabel("Bit Error Rate (BER)");
title("BPSK BER vs SNR");
legend("Simulated", "Theoretical");
grid on;
