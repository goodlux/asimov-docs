# ASIMOV Image Metadata Extraction Modules

## Executive Summary

A suite of ASIMOV modules for extracting rich metadata from image files, particularly professional/RAW formats. These modules convert binary image metadata into RDF triples/JSON-LD, enabling semantic queries over photo collections.

## Motivation

Professional photographers and AI vision systems work with images containing rich metadata:
- **Camera settings**: ISO, aperture, shutter speed, lens info
- **Location data**: GPS coordinates, altitude
- **Color profiles**: ColorSpace, white balance
- **AI-relevant**: Face regions, subject detection areas
- **RAW processing**: Development settings, adjustments

This metadata is trapped in binary formats. ASIMOV modules can liberate it as queryable knowledge.

## Module Suite

### 1. asimov-dng-module
Extracts metadata from Adobe DNG (Digital Negative) files

### 2. asimov-canon-raw-module
Handles Canon's CR2/CR3 RAW formats

### 3. asimov-exiftool-module
Universal wrapper around ExifTool (handles 200+ formats)

## Architecture Comparison

### Option A: Native Rust Libraries

```
DNG File → dng-rs parser → RDF Triples
CR2 File → rawloader crate → RDF Triples
```

**Pros**: Fast, pure Rust, no dependencies
**Cons**: Limited format support, maintenance burden

### Option B: ExifTool Wrapper (Recommended)

```
Any Image → ExifTool (subprocess) → JSON → RDF Triples
```

**Pros**: 200+ formats, battle-tested, constantly updated
**Cons**: Requires ExifTool installation

## Implementation: asimov-exiftool-module

### Why ExifTool?

- Supports DNG, CR2, CR3, NEF, ARW, and 200+ other formats
- Extracts 15,000+ different tags
- Actively maintained for 20+ years
- Can read/write metadata
- JSON output mode perfect for conversion

### Module Design

```rust
// src/main.rs
use std::process::Command;
use serde_json::Value;

pub struct ExifToolExtractor {
    exiftool_path: String,
}

impl ExifToolExtractor {
    pub fn extract(&self, image_path: &str) -> Result<Vec<JsonLd>> {
        // Run exiftool with JSON output
        let output = Command::new(&self.exiftool_path)
            .args(&["-json", "-all", image_path])
            .output()?;

        // Parse JSON
        let metadata: Value = serde_json::from_slice(&output.stdout)?;

        // Convert to RDF triples
        self.metadata_to_triples(metadata)
    }

    fn metadata_to_triples(&self, metadata: Value) -> Result<Vec<JsonLd>> {
        let mut triples = Vec::new();

        // Core EXIF data
        if let Some(make) = metadata["Make"].as_str() {
            triples.push(json!({
                "@context": "https://asimov.systems/photo#",
                "@type": "CameraMake",
                "value": make
            }));
        }

        // GPS data
        if let Some(lat) = metadata["GPSLatitude"].as_f64() {
            triples.push(json!({
                "@context": "http://www.w3.org/2003/01/geo/wgs84_pos#",
                "@type": "Point",
                "lat": lat,
                "long": metadata["GPSLongitude"].as_f64()
            }));
        }

        // Camera settings
        if let Some(iso) = metadata["ISO"].as_u64() {
            triples.push(json!({
                "@context": "https://asimov.systems/photo#",
                "@type": "ExposureSettings",
                "iso": iso,
                "aperture": metadata["FNumber"].as_f64(),
                "shutterSpeed": metadata["ExposureTime"].as_str(),
                "focalLength": metadata["FocalLength"].as_str()
            }));
        }

        Ok(triples)
    }
}
```

### Ontology Design

```turtle
# photo.ttl - Photography Ontology
@prefix photo: <https://asimov.systems/photo#> .
@prefix exif: <http://www.w3.org/2003/12/exif/ns#> .
@prefix geo: <http://www.w3.org/2003/01/geo/wgs84_pos#> .

# Camera Equipment
photo:Camera a rdfs:Class .
photo:Lens a rdfs:Class .

photo:make a rdf:Property ;
    rdfs:domain photo:Camera ;
    rdfs:range xsd:string .

photo:model a rdf:Property ;
    rdfs:domain photo:Camera ;
    rdfs:range xsd:string .

# Exposure Settings
photo:Exposure a rdfs:Class .

photo:iso a rdf:Property ;
    rdfs:domain photo:Exposure ;
    rdfs:range xsd:integer .

photo:aperture a rdf:Property ;
    rdfs:domain photo:Exposure ;
    rdfs:range xsd:decimal .

photo:shutterSpeed a rdf:Property ;
    rdfs:domain photo:Exposure ;
    rdfs:range xsd:string .

# RAW Processing
photo:RawSettings a rdfs:Class .

photo:whiteBalance a rdf:Property ;
    rdfs:domain photo:RawSettings ;
    rdfs:range xsd:integer .

photo:exposure a rdf:Property ;
    rdfs:domain photo:RawSettings ;
    rdfs:range xsd:decimal .

# AI/ML Relevant
photo:FaceRegion a rdfs:Class .

photo:hasFace a rdf:Property ;
    rdfs:range photo:FaceRegion .
```

## Output Examples

### DNG File Metadata
```json
{
  "@context": {
    "photo": "https://asimov.systems/photo#",
    "exif": "http://www.w3.org/2003/12/exif/ns#",
    "geo": "http://www.w3.org/2003/01/geo/wgs84_pos#"
  },
  "@id": "file:///images/IMG_0001.DNG",
  "@type": "photo:Photograph",

  "photo:camera": {
    "@type": "photo:Camera",
    "photo:make": "Canon",
    "photo:model": "EOS R5",
    "photo:serialNumber": "123456789"
  },

  "photo:exposure": {
    "@type": "photo:Exposure",
    "photo:iso": 400,
    "photo:aperture": 2.8,
    "photo:shutterSpeed": "1/200",
    "photo:focalLength": "85mm"
  },

  "geo:location": {
    "@type": "geo:Point",
    "geo:lat": 37.7749,
    "geo:long": -122.4194,
    "geo:alt": 52
  },

  "photo:timestamp": "2024-11-22T15:30:00Z",

  "photo:colorSpace": "Adobe RGB",
  "photo:bitDepth": 14,

  "photo:faces": [
    {
      "@type": "photo:FaceRegion",
      "photo:bounds": "0.3,0.2,0.5,0.6",
      "photo:name": "Unknown Face 1"
    }
  ]
}
```

## Module Manifest

```yaml
name: exiftool
version: 0.1.0
description: Universal image metadata extraction via ExifTool
type: reader
author: spacegoatai

inputs:
  - image/x-adobe-dng
  - image/x-canon-cr2
  - image/x-canon-cr3
  - image/x-nikon-nef
  - image/x-sony-arw
  - image/jpeg
  - image/tiff
  - image/heic
  - video/mp4  # ExifTool handles video too!

outputs:
  - application/ld+json

requires:
  - exiftool  # System dependency

programs:
  reader:
    command: asimov-exiftool-reader
    args:
      - --format=jsonld
      - --extract-all

config:
  tag_groups:
    essential:  # Minimal extraction
      - Make
      - Model
      - DateTimeOriginal
      - GPS*

    exposure:  # Camera settings
      - ISO
      - FNumber
      - ExposureTime
      - FocalLength
      - LensModel

    raw:  # RAW processing
      - WhiteBalance
      - ColorSpace
      - ColorProfile
      - RawSettings

    ai:  # AI-relevant
      - RegionInfo
      - SubjectArea
      - FaceRegions
      - ImageDescription
```

## Use Cases

### 1. Photography Workflow
```bash
# Find all photos shot at high ISO in low light
asimov-exiftool-reader *.DNG | \
  asimov-query "SELECT ?photo WHERE { ?photo photo:iso ?iso . FILTER(?iso > 6400) }"
```

### 2. Location-Based Queries
```bash
# Extract GPS from photos and find nearby landmarks
asimov-exiftool-reader vacation/*.CR3 | \
  asimov-location-enricher | \
  asimov-query "What landmarks are near these photos?"
```

### 3. AI Training Data
```bash
# Find all portraits with specific camera settings
asimov-exiftool-reader dataset/*.DNG | \
  asimov-query "SELECT ?img WHERE {
    ?img photo:hasFace ?face .
    ?img photo:aperture ?f .
    FILTER(?f < 2.0)
  }"
```

### 4. Asset Management
```bash
# Index entire photo library
find /Photos -name "*.CR2" -o -name "*.DNG" | \
  xargs asimov-exiftool-reader | \
  asimov-graph-writer --index=photo-library
```

## Integration with ASIMOV Ecosystem

### With Vision Modules
```
Camera Module → RAW File → ExifTool Module → Metadata
                    ↓
              Vision AI Module → Object Detection
                    ↓
            Combined Knowledge Graph
```

### With LLM Module
```
Photo Metadata → LLM → Natural Language Description
"This sunset photo was taken at Golden Gate Bridge with a wide angle lens at f/11"
```

## Performance Considerations

### ExifTool Subprocess
- ~100ms per image startup overhead
- Batch mode available: `exiftool -stay_open`
- Can process directories recursively

### Optimization Strategies
1. **Batch Processing**: Process multiple files in one ExifTool call
2. **Caching**: Cache extracted metadata
3. **Selective Extraction**: Only extract needed tags
4. **Parallel Processing**: Multiple ExifTool instances

## Alternative: Native Rust Implementation

For specific formats, pure Rust might be worth it:

```rust
// Using rawloader crate
use rawloader::RawLoader;

let raw = RawLoader::new().decode_file(path)?;
let metadata = raw.metadata;
```

But ExifTool's breadth is hard to beat.

## Conclusion

ExifTool wrapped as an ASIMOV module provides:
- **Universal format support** (200+ formats)
- **Rich metadata extraction** (15,000+ tags)
- **Battle-tested reliability**
- **Semantic output** via JSON-LD

This turns every photo's metadata into queryable knowledge, enabling:
- Smart photo organization
- AI training data curation
- Forensic analysis
- Automated workflow triggers

The same pattern works for video, audio, and documents - ExifTool handles them all!

---

*"From binary metadata to semantic knowledge: Every photo tells a thousand facts"*