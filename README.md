# Silent Speech Recognition based on Surface EMG Signals

## Project Overview

This project implements silent speech recognition using machine learning and deep learning algorithms based on high-density surface electromyography (sEMG) signals. By capturing facial muscle electrical signals, the system can recognize language content expressed in both voiced and silent conditions.

## Data Collection

- **Acquisition Method**: High-density sEMG electrodes placed on relevant facial muscles
- **Recording Conditions**:
  - Voiced state (Voice)
  - Silent state (Silent)
- **Language Materials**:
  - Phonemes
  - Words
  - Phrases
  - Sentences

## Project Structure

### Main Code Files

```
├── test1_silent.m              # Machine learning classification for silent state (KNN, Random Forest)
├── test1_voice.m               # Machine learning classification for voiced state (KNN, Random Forest)
├── test_cnn.m                  # CNN classification using raw EMG signals
├── test_cnn_feature.m          # CNN classification using extracted features
├── test_cnn_feature_fixed.m    # CNN classification using repaired features
├── heatmap.m                   # Spatial heatmap visualization of EMG signals
└── functions/                  # Utility functions folder
    ├── Feature extraction methods
    └── Bad channel repair algorithms
```

## Algorithm Methods

### 1. Traditional Machine Learning
- **K-Nearest Neighbors (KNN)**
- **Random Forest**
- Separate classification for voiced and silent states

### 2. Deep Learning
- **Convolutional Neural Networks (CNN)**
- Supports both raw signal and feature input modes

### 3. Signal Processing
- **Feature Extraction**: Extract key features from raw EMG signals
- **Bad Channel Repair**: Handle channel failures during acquisition
- **Spatial Visualization**: Generate heatmaps based on electrode positions

## Usage Guide

### Environment Requirements
- MATLAB (Recommended version R2018a or higher)

### Quick Start

1. **Basic Classification**:
   - Silent state: Run `test1_silent.m`
   - Voiced state: Run `test1_voice.m`

2. **Deep Learning**:
   - Raw signals: Run `test_cnn.m`
   - Feature classification: Run `test_cnn_feature.m`
   - Repaired features: Run `test_cnn_feature_fixed.m`

3. **Visualization**:
   - Run `heatmap.m` to view spatial distribution of EMG signals

### Data Processing Pipeline

1. Raw EMG signal acquisition
2. Bad channel detection and repair (`functions/`)
3. Feature extraction (`functions/`)
4. Model training and classification
5. Result visualization

## Technical Features

- 🎯 Dual-mode recognition for voiced and silent states
- 🔧 Comprehensive bad channel repair mechanism
- 📊 Multi-dimensional feature extraction
- 🧠 Integration of traditional ML and deep learning
- 👁️ Intuitive spatial heatmap visualization

## Application Scenarios

- Silent human-computer interaction interfaces
- Assistive communication for speech disorders
- Secure communication scenarios
- Silent control in virtual reality/augmented reality

## Notes

- Ensure correct configuration of data file paths
- Check completeness of functions folder before feature extraction
- Adjust model parameters according to specific data

## Future Extensions

- Add more deep learning models
- Optimize real-time processing performance
- Expand multi-language support
- Develop real-time recognition systems

---

*Note: This project focuses on the application of surface EMG signals in silent speech recognition, providing a complete algorithm framework and implementation for related research fields.*
