# 모듈 의존성 그래프

> `python3 scripts/spm_graph.py` 로 자동 생성됩니다. 수동 편집하지 마세요.

```mermaid
flowchart TD
    Core["Core"]
    Data["Data"]
    DesignSystem["DesignSystem"]
    Domain["Domain"]
    FeatureSearch["FeatureSearch"]
    FeatureWeather["FeatureWeather"]
    Networking["Networking"]
    WeatherApp["WeatherApp"]

    Data --> Core
    Data --> Domain
    Data --> Networking
    DesignSystem --> Core
    Domain --> Core
    FeatureSearch --> Core
    FeatureSearch --> Domain
    FeatureSearch --> DesignSystem
    FeatureWeather --> Core
    FeatureWeather --> Domain
    FeatureWeather --> DesignSystem
    Networking --> Core
    WeatherApp --> Core
    WeatherApp --> Networking
    WeatherApp --> Domain
    WeatherApp --> Data
    WeatherApp --> DesignSystem
    WeatherApp --> FeatureSearch
    WeatherApp --> FeatureWeather

    classDef app fill:#ffd6a5,stroke:#333,color:#000;
    class WeatherApp app;
    classDef feature fill:#caffbf,stroke:#333,color:#000;
    class FeatureSearch,FeatureWeather feature;
    classDef design fill:#a0c4ff,stroke:#333,color:#000;
    class DesignSystem design;
    classDef data fill:#ffc6ff,stroke:#333,color:#000;
    class Data data;
    classDef domain fill:#fdffb6,stroke:#333,color:#000;
    class Domain domain;
    classDef infra fill:#9bf6ff,stroke:#333,color:#000;
    class Networking infra;
    classDef foundation fill:#d3d3d3,stroke:#333,color:#000;
    class Core foundation;
```
