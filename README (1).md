# Lab 4 — Noise and Filtering (Image Processing — DSP)

**Learning outcomes**
- Model Gaussian and salt-and-pepper noise
- Measure MSE and SNR
- Compare mean, median, and Gaussian filters for noise reduction

## How to run
1. Open MATLAB.
2. Place `lab4_noise_filtering.m` and your test image (e.g., `peppers.png`) in the same folder.
3. Run the script:
   ```matlab
   lab4_noise_filtering
   ```
4. All figures will be saved to the `figures/` folder automatically.

> If `peppers.png` is missing, the script falls back to `cameraman.tif`, or a synthetic image.

## What to submit
- **Screenshots** of the figures saved in `figures/`
- **Short explanations** answering:
  - Which noise is best removed by the **median** filter and why?
  - Why do **linear filters** blur edges more than median?
  - One idea for an **adaptive** filter that preserves detail.
- Submit **only your GitHub URL**.

## Figures generated
- `figures/noise_types.png` — Original vs Gaussian noise vs Salt & Pepper
- `figures/linear_filters.png` — Mean vs Gaussian filters (for both noise types)
- `figures/median_vs_mean.png` — Median vs Mean (S&P on top, Gaussian on bottom)
- `figures/zoomed_crops.png` — Zoomed comparison to inspect edges/details

## Metrics
The script prints **MSE** and **SNR (dB)** before and after filtering.
SNR is computed as:
\[ \mathrm{SNR(dB)} = 10\log_{10}\big( \tfrac{\mathrm{var}(I)}{\mathrm{MSE}} \big) \]
where `I` is the clean reference image.

## Quick notes
- **Median** filtering typically excels for **salt-and-pepper** noise by removing isolated impulses with minimal blurring.
- **Mean/Gaussian** filters are better for **Gaussian** noise but tend to **blur edges** because they average across intensity changes.
