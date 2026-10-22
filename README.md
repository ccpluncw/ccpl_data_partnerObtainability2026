# Partner obtainability: data and analysis scripts

Data and R scripts for three pre-registered experiments on how obtainability cues interact with mate value in initial partner choice. The preregistration is at <https://osf.io/dm97s>.

| Folder | Obtainability cue | Script prefix |
|---|---|---|
| `Exp 1` | the partner's distance from the participant | `datingDist` |
| `Exp 2` | the partner's interest in the participant | `datingLike` |
| `Exp 3` | the partner's selectiveness | `datingSelect` |

## Layout

Each experiment has a `data/` folder, one pre-registered pipeline and three exploratory variants. All four pipelines read the same data from `data/`. Each variant is a copy of the pre-registered scripts with one change.

| Folder | Change from pre-registered | Supplementary Materials section |
|---|---|---|
| `pre-registered/` | none | Pre-registered; Boundary only |
| `exploratory/Fast RT exclusion only/` | excludes participants with 10% or more of trials at or below 250 ms | Fast RT |
| `exploratory/Increased grouped trial n only/` | raises the minimum trials per grouped cell in the RRW fit from 40 to 60 | Increased grouped data minimum trial number only |
| `exploratory/All exploratory changes/` | both changes | main-text exploratory analyses |

The model specifications (`RRW/modelspecs_*.r`) are the same in all four folders. They fit eight models: Simple, Start Point, Value Change, and Start Point + Value Change, each with and without a boundary term for trials where the two partners share the same obtainability level (the `sameB` models). The boundary models are exploratory. In `pre-registered/` the four models without the boundary term are the pre-registered analysis, and the four `sameB` models are the "Boundary only" analysis in the Supplementary Materials.

| File | Contents |
|---|---|
| `data/mergedDatingData.txt.gz` | trial-level data, all participants (gzipped tab-delimited text; R reads it directly) |
| `data/*OverlapsSingle.txt.gz` | value overlap for each pair of partner profiles |
| `*_correct.txt` | manipulation-check responses, one row per participant (in each pipeline folder) |
| `*DBfile.txt` | data-processing parameters (data file paths, RT trimming, chance threshold, minimum trials) |
| `*DataPrep.r` | data preparation, exclusions and the RT/p(HVO) analyses |
| `maniexclusion.r`, `incomplete_exclusion.r`, `fast_rt_exclusion.r` | participant exclusions |
| `getDemographics.r` | age and gender for the full and analysed samples (`pre-registered/` only) |
| `RRW/runRRW_*.r`, `RRW/modelspecs_*.r` | RRW model fitting |

## Running the analysis

Set the working directory to a pipeline folder (for example `Exp 1/pre-registered`) and run:

1. `*DataPrep.r`, which writes `analysisReadyData.sn.txt` (trial-level data after exclusions and RT detrending, the input to the RRW fits) and `analysisReadyData.gp.txt`, along with the group and item plots.
2. `getDemographics.r` (in `pre-registered/` only), which writes `demographics.txt`.
3. `RRW/runRRW_*.r`, with the working directory set to that `RRW/` folder. It writes one subfolder of fits per model and a `*freeParameterRunStats.txt` file comparing the models by BIC.

The data preparation applies the exclusions in this order:

1. remove practice trials
2. exclude participants who failed the manipulation check
3. exclude participants who completed fewer than 75% of the 240 trials
4. fast-RT exclusion (exploratory variants only)
5. the RT and chance-performance filters set in `*DBfile.txt`

The RRW fits are slow. Each model runs 2,500 grid-search loops with 500 random walks per step. Setting `test <- TRUE` at the top of `runRRW_*.r` runs a short version to check the setup.

## Requirements

R, with dplyr and stringr from CRAN, and four packages from GitHub. The commits below are the versions used for the reported analyses.

```r
install.packages(c("dplyr", "stringr", "remotes"))
remotes::install_github("ccpluncw/ccpl_R_chutils@9ccef89")
remotes::install_github("ccpluncw/ccpl_R_chMorals@1e7a791")
remotes::install_github("ccpluncw/ccpl_R_smartGridSearch@2e566da")
remotes::install_github("ccpluncw/ccpl_R_RRW@3434eeb")
```

## License

CC BY 4.0. See `License`.
