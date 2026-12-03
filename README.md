# CourtVision

A containerized ETL pipeline for analyzing tennis player
movement, ball tracking, and shot statistics using computer
vision data.

## Project Overview

CourtVision converts raw tennis tracking data into structured
performance analytics. The goal is to demonstrate how computer
vision and data engineering can be combined to analyze sports
performance.

The project uses pretrained computer vision models to detect
players, the tennis ball, and court boundaries. A separate ETL
pipeline cleans, transforms, and summarizes these detections.

## System Architecture

![CourtVision Architecture](assets/architecture.png)

Computer vision preprocessing takes place outside the Docker
container. The container processes fixed JSON datasets, allowing
the pipeline to run without downloading or executing large
machine learning models.

## Data Sources

The sample dataset was generated using a seven-second professional
tennis rally processed with pretrained computer vision models.

- Total frames: 214
- Frame rate: 30 FPS
- Resolution: 1920 x 1080
- Players tracked: 2
- Candidate shot events: 5

The computer vision implementation is based on:

[Abdullah Tarek's Tennis Analysis Project](https://github.com/abdullahtarek/tennis_analysis)

The original project uses YOLO for player and ball detection
and a neural network for court keypoint detection.

The CourtVision ETL pipeline is a separate implementation
designed to process the resulting tracking data.

## Input Data

The pipeline processes three fixed JSON files:

| File | Description |
|---|---|
| sample_tracking.json | Raw player and ball bounding boxes and video metadata |
| court_calibration.json | Court keypoints and selected player IDs |
| shot_events.json | Candidate shot events and frame numbers |

## ETL Pipeline

### Extract

- Read structured JSON input files.
- Validate required fields.
- Validate video dimensions and frame rate.
- Verify that detection counts match the total number of frames.

### Transform

- Validate bounding box coordinates.
- Convert bounding boxes into tracking coordinates.
- Calculate timestamps using the actual video frame rate.
- Identify potential ball tracking outliers.
- Interpolate missing ball detections across short gaps.
- Filter detections to include only the competing players.
- Apply homography to estimate court positions in meters.
- Smooth player coordinates using a seven-frame rolling average.
- Calculate player movement distances and speeds.
- Estimate shot attribution and calculate tracking coverage.
- Generate performance summaries and data quality metrics.

### Load

The pipeline saves four CSV datasets and one JSON quality report.
A Docker bind mount allows the results to persist on the host
machine after the container exits.

## Requirements

- Docker or Rancher Desktop with the Moby container engine
- Git

No API keys, cloud accounts, or local Python dependencies are
required to run the containerized sample pipeline.

## Build the Docker Image

Run the following command from the project root:

```bash
docker build -t courtvision:1.0 .
```

## Run the Pipeline

Create an output directory and execute the container:

```bash
mkdir -p docker_output

docker run --rm \
  -v "$PWD/docker_output:/app/output" \
  courtvision:1.0
```

The generated files will remain in docker_output/ after the
container finishes.

## Automated Tests

Run all eight automated tests inside Docker:

```bash
docker run --rm courtvision:1.0 python -m pytest tests/ -v
```

The tests cover:

1. Data extraction
2. Bounding box transformations
3. Invalid and missing data
4. Outlier rejection
5. Missing-value interpolation
6. Player movement calculations
7. File loading
8. Complete ETL pipeline execution

All eight tests passed during local and containerized testing.

## Output Files

| File | Records | Description |
|---|---:|---|
| ball_tracking.csv | 214 | Cleaned ball tracking coordinates |
| player_tracking.csv | 428 | Player positions and movement statistics |
| shot_statistics.csv | 5 | Candidate shot events and quality indicators |
| player_summary.csv | 2 | Aggregated player performance |
| data_quality.json | N/A | Dataset coverage and processing metrics |

Reference results from a successful execution are stored in
expected_output/.

## Sample Results

### Player Performance

| Metric | Player 1 | Player 2 |
|---|---:|---:|
| Distance covered | 14.93 m | 20.18 m |
| Average movement speed | 7.57 km/h | 10.23 km/h |
| Maximum movement speed | 15.30 km/h | 22.17 km/h |
| Detection coverage | 100% | 100% |

### Ball Tracking Quality

| Metric | Result |
|---|---:|
| Total frames | 214 |
| Original ball detections | 96 |
| Outliers removed | 0 |
| Interpolated frames | 45 |
| Usable ball frames | 141 |
| Remaining missing frames | 73 |
| Original detection coverage | 44.86% |
| Processed tracking coverage | 65.89% |

Short-gap interpolation increased available tracking coverage
by 21.03 percentage points without filling longer missing
segments.

### Runtime Metrics

| Metric | Result |
|---|---:|
| Frames processed | 214 |
| Player records | 428 |
| Candidate shot records | 5 |
| Total CSV records written | 649 |
| Local ETL runtime | 0.138 seconds |
| Docker ETL runtime | 0.048 seconds |
| Containerized tests | 8/8 passed |

These runtimes describe individual observed ETL executions
and exclude computer vision inference and Docker startup.

## Project Structure

```text
courtvision/
├── assets/
│   └── architecture.png
├── data/
│   ├── sample_tracking.json
│   ├── court_calibration.json
│   └── shot_events.json
├── expected_output/
├── scripts/
│   └── export_detections.py
├── src/
│   ├── __init__.py
│   ├── extract.py
│   ├── transform.py
│   ├── load.py
│   └── pipeline.py
├── tests/
│   └── test_pipeline.py
├── .dockerignore
├── .gitignore
├── Dockerfile
├── requirements-etl.txt
└── README.md
```

## Technologies

- Python 3.11
- Pandas
- NumPy
- OpenCV
- YOLO
- PyTorch
- Pytest
- Docker
- Rancher Desktop
- Git

## Limitations

- Ball detections may be missing due to motion blur, occlusion,
  or the small size of the tennis ball.
- Interpolated positions are estimates rather than direct
  observations.
- Homography estimates positions on a two-dimensional court
  surface and cannot accurately reconstruct airborne ball height.
- Player movement statistics are approximate and affected by
  detection noise and smoothing.
- Candidate shot events and player assignments have not been
  independently verified.
- No shot speed estimates met the data quality requirements
  for the current sample.
- The current pipeline processes recorded tracking data rather
  than live tennis footage.

## Future Improvements

- Improved tennis ball detection
- Live or near-real-time video processing
- Interactive player performance dashboard
- Player positioning heatmaps
- Database storage
- Cloud deployment
- Improved shot classification and attribution

## Credits

Computer vision reference implementation:
Abdullah Tarek — Tennis Analysis.

Sample footage: ATP / Tennis TV broadcast footage included
in the reference repository.

CourtVision ETL pipeline developed as part of DS2022
Data Project 1 at the University of Virginia.

Third-party footage, model weights, and reference source code
remain subject to their respective ownership and licensing terms.

## License

The original CourtVision ETL source code is licensed under
the MIT License.

Third-party computer vision code, pretrained model weights,
source footage, and third-party data are not covered by
this license.