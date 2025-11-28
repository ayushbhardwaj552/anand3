clc; clear; close;

// -------- Parameters --------
num = 1000;            // number of QPSK symbols
snr_db = 20;           // SNR in dB

// -------- Random Bits --------
bits = grand(1, 2*num, "uin", 0, 1);

// Index vectors (NO $ used)
idx_I = 1:2:(2*num - 1);
idx_Q = 2:2:(2*num);

// -------- QPSK Mapping --------
I = 2*bits(idx_I) - 1;
Q = 2*bits(idx_Q) - 1;

tx = (I + %i*Q) / sqrt(2);

// -------- Noise --------
snr = 10^(snr_db/10);
noise_pow = 1/snr;

noise = sqrt(noise_pow/2) * (rand(1,num) + %i*rand(1,num));
rx = tx + noise;

// -------- Function to draw axes (origin lines) --------
function draw_axes()
    plot([-2 2], [0 0], 'k-');   // X-axis
    plot([0 0], [-2 2], 'k-');   // Y-axis
endfunction

// -------- Plotting --------
figure();

// --- 1. Ideal QPSK ---
subplot(3,1,1);
plot(real(tx), imag(tx), 'bo');
draw_axes();
title("QPSK Constellation (No Noise)");
xlabel("In-Phase"); ylabel("Quadrature");
xgrid();
a = gca(); a.data_bounds = [-2 -2; 2 2];

// --- 2. Only AWGN Noise ---
subplot(3,1,2);
plot(real(noise), imag(noise), 'g.');
draw_axes();
title("AWGN Noise Samples");
xlabel("Real Part"); ylabel("Imag Part");
xgrid();
a = gca(); a.data_bounds = [-2 -2; 2 2];

// --- 3. QPSK with AWGN ---
subplot(3,1,3);
plot(real(rx), imag(rx), 'm.');
draw_axes();
title("QPSK with AWGN Noise");
xlabel("In-Phase"); ylabel("Quadrature");
xgrid();
a = gca(); a.data_bounds = [-2 -2; 2 2];
