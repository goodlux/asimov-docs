# Tree-sitter to Web of Code: Bridged Ontology Design for ASIMOV

## Executive Summary

A tree-sitter-based code extraction module that emits language-specific instances conforming to predefined ontologies, which are then mapped to the universal Web of Code (WoC) ontology through bridge rules. This satisfies ASIMOV's requirement for predefined ontologies while preserving rich language-specific semantics.

## Core Innovation: Three-Layer Ontology Architecture

```
┌─────────────────────────────────────────────┐
│         Web of Code (Universal)             │
│    Function, Class, Variable, Module        │
└─────────────────────────────────────────────┘
                    ↑ Bridge
┌─────────────────────────────────────────────┐
│     Language-Specific Ontologies            │
│  python:FunctionDef  js:ArrowFunction       │
│  python:ClassDef     rust:impl_block        │
└─────────────────────────────────────────────┘
                    ↑ Instances
┌─────────────────────────────────────────────┐
│        Tree-sitter AST Nodes                │
│   (Parsed from source code)                 │
└─────────────────────────────────────────────┘
```

## Key Principle: Ontologies Predefined, Instances Generated

Unlike Repolex's dynamic ontology generation, ASIMOV modules:
1. **Use predefined ontologies** (checked into the repo)
2. **Emit instances** that conform to these ontologies
3. **Bridge rules** map language-specific → universal

## Ontology Structure

### 1. Web of Code (Universal) Ontology

Core concepts shared across all programming languages:

```turtle
# woc.ttl - Web of Code Universal Ontology
@prefix woc: <https://webofcode.org/ontology#> .
@prefix rdfs: <http://www.w3.org/2000/01/rdf-schema#> .

woc:CodeElement rdfs:subClassOf rdfs:Resource .

woc:Function rdfs:subClassOf woc:CodeElement .
woc:Class rdfs:subClassOf woc:CodeElement .
woc:Method rdfs:subClassOf woc:Function .
woc:Variable rdfs:subClassOf woc:CodeElement .
woc:Module rdfs:subClassOf woc:CodeElement .
woc:Import rdfs:subClassOf woc:CodeElement .

# Properties
woc:hasName rdfs:domain woc:CodeElement .
woc:hasParameter rdfs:domain woc:Function .
woc:returns rdfs:domain woc:Function .
woc:calls rdfs:domain woc:Function .
woc:defines rdfs:domain woc:Module .
woc:imports rdfs:domain woc:Module .
```

### 2. Language-Specific Ontologies

Each language has its own ontology capturing language-specific concepts:

#### Python Ontology
```turtle
# python.ttl
@prefix py: <https://asimov.systems/ontology/python#> .
@prefix woc: <https://webofcode.org/ontology#> .

py:FunctionDef rdfs:subClassOf py:Statement .
py:AsyncFunctionDef rdfs:subClassOf py:FunctionDef .
py:ClassDef rdfs:subClassOf py:Statement .
py:Lambda rdfs:subClassOf py:Expression .

# Python-specific properties
py:hasDecorator rdfs:domain py:FunctionDef .
py:isAsync rdfs:domain py:FunctionDef .
py:hasDocstring rdfs:domain py:FunctionDef .
```

#### JavaScript Ontology
```turtle
# javascript.ttl
@prefix js: <https://asimov.systems/ontology/javascript#> .

js:FunctionDeclaration rdfs:subClassOf js:Declaration .
js:ArrowFunction rdfs:subClassOf js:Expression .
js:ClassDeclaration rdfs:subClassOf js:Declaration .
js:AsyncFunction rdfs:subClassOf js:Function .

# JavaScript-specific
js:isArrow rdfs:domain js:Function .
js:isGenerator rdfs:domain js:Function .
js:hasJSXElement rdfs:domain js:Component .
```

#### Rust Ontology
```turtle
# rust.ttl
@prefix rust: <https://asimov.systems/ontology/rust#> .

rust:fn_item rdfs:subClassOf rust:Item .
rust:impl_block rdfs:subClassOf rust:Item .
rust:trait_item rdfs:subClassOf rust:Item .
rust:struct_item rdfs:subClassOf rust:Item .

# Rust-specific
rust:isPublic rdfs:domain rust:Item .
rust:hasLifetime rdfs:domain rust:fn_item .
rust:isUnsafe rdfs:domain rust:fn_item .
```

### 3. Bridge Rules

Mappings between language-specific and universal concepts:

```turtle
# bridge-rules.ttl
@prefix bridge: <https://asimov.systems/ontology/bridge#> .
@prefix py: <https://asimov.systems/ontology/python#> .
@prefix js: <https://asimov.systems/ontology/javascript#> .
@prefix rust: <https://asimov.systems/ontology/rust#> .
@prefix woc: <https://webofcode.org/ontology#> .

# Python → WoC
py:FunctionDef bridge:mapsTo woc:Function .
py:AsyncFunctionDef bridge:mapsTo woc:Function .
py:ClassDef bridge:mapsTo woc:Class .
py:Lambda bridge:mapsTo woc:Function .

# JavaScript → WoC
js:FunctionDeclaration bridge:mapsTo woc:Function .
js:ArrowFunction bridge:mapsTo woc:Function .
js:ClassDeclaration bridge:mapsTo woc:Class .

# Rust → WoC
rust:fn_item bridge:mapsTo woc:Function .
rust:impl_block bridge:mapsTo woc:Class .
rust:trait_item bridge:mapsTo woc:Interface .
```

## Module Implementation

### Instance Generation (Not Ontology Generation!)

```rust
impl TreeSitterModule {
    fn process_node(&self, node: Node, language: &str) -> JsonLd {
        match language {
            "python" => self.emit_python_instance(node),
            "javascript" => self.emit_js_instance(node),
            "rust" => self.emit_rust_instance(node),
            _ => panic!("Unsupported language")
        }
    }

    fn emit_python_instance(&self, node: Node) -> JsonLd {
        match node.kind() {
            "function_definition" => {
                json!({
                    "@context": {
                        "py": "https://asimov.systems/ontology/python#",
                        "woc": "https://webofcode.org/ontology#"
                    },
                    "@type": "py:FunctionDef",
                    "@id": generate_uri(&node),
                    "py:name": node.child_by_field_name("name"),
                    "py:hasDecorator": extract_decorators(&node),
                    "woc:hasName": node.child_by_field_name("name"), // Bridge annotation
                })
            }
            // ... other node types
        }
    }
}
```

## JSON-LD Output Examples

### Python Function
```json
{
  "@context": {
    "py": "https://asimov.systems/ontology/python#",
    "woc": "https://webofcode.org/ontology#",
    "bridge": "https://asimov.systems/ontology/bridge#"
  },
  "@type": "py:FunctionDef",
  "@id": "file:///main.py#func_hello",
  "py:name": "hello",
  "py:hasDecorator": ["@cache"],
  "py:isAsync": false,
  "py:hasDocstring": "Says hello",
  "bridge:mapsTo": "woc:Function",
  "woc:hasName": "hello"
}
```

### JavaScript Arrow Function
```json
{
  "@context": {
    "js": "https://asimov.systems/ontology/javascript#",
    "woc": "https://webofcode.org/ontology#"
  },
  "@type": "js:ArrowFunction",
  "@id": "file:///app.js#arrow_getUserData",
  "js:isAsync": true,
  "js:isArrow": true,
  "bridge:mapsTo": "woc:Function",
  "woc:hasName": "getUserData"
}
```

## Query Patterns

### Language-Specific Query
```sparql
# Find all Python async functions
SELECT ?func WHERE {
  ?func a py:FunctionDef .
  ?func py:isAsync true .
}
```

### Universal Query via Bridge
```sparql
# Find all functions across all languages
SELECT ?func WHERE {
  ?func bridge:mapsTo woc:Function .
}
```

### Cross-Language Pattern
```sparql
# Find all async functions (Python, JS, Rust)
SELECT ?func WHERE {
  { ?func a py:FunctionDef ; py:isAsync true }
  UNION
  { ?func a js:AsyncFunction }
  UNION
  { ?func a rust:fn_item ; rust:isAsync true }
}
```

## Module Structure

```
asimov-treesitter-woc/
├── Cargo.toml
├── ontologies/
│   ├── woc.ttl              # Web of Code universal
│   ├── languages/
│   │   ├── python.ttl        # Python ontology
│   │   ├── javascript.ttl    # JavaScript ontology
│   │   ├── rust.ttl          # Rust ontology
│   │   └── ...
│   └── bridges/
│       ├── python-woc.ttl    # Python → WoC mappings
│       ├── js-woc.ttl        # JS → WoC mappings
│       └── rust-woc.ttl      # Rust → WoC mappings
├── src/
│   ├── main.rs
│   ├── instance_emitter.rs   # Instance generation logic
│   └── bridge_mapper.rs      # Bridge rule application
└── tests/
    └── ...
```

## Advantages of This Approach

1. **Satisfies ASIMOV's Requirements**: All ontologies are predefined
2. **Preserves Language Richness**: Each language keeps its specific concepts
3. **Enables Universal Queries**: Bridge rules allow cross-language reasoning
4. **Extensible**: New languages just need ontology + bridge rules
5. **Versioned Ontologies**: Can evolve ontologies with backward compatibility
6. **Type-Safe**: Ontology validation at compile/load time

## Comparison with Pure Dynamic Generation

| Aspect | Dynamic (Repolex) | Bridged (This Design) |
|--------|------------------|-----------------------|
| Ontology Creation | Runtime | Design-time |
| Flexibility | High | Controlled |
| Consistency | Variable | Guaranteed |
| Query Complexity | Simple | Rich (multi-level) |
| Performance | Generation overhead | Fast instance emission |

## Implementation Phases

### Phase 1: Core Languages
- [ ] WoC universal ontology
- [ ] Python ontology + bridge
- [ ] JavaScript ontology + bridge
- [ ] Rust ontology + bridge

### Phase 2: Instance Generation
- [ ] Tree-sitter integration
- [ ] Instance emitter per language
- [ ] JSON-LD serialization

### Phase 3: Bridge Processing
- [ ] Bridge rule engine
- [ ] SPARQL query support
- [ ] Cross-language queries

### Phase 4: Additional Languages
- [ ] Go, Java, C++, Ruby, etc.
- [ ] Each needs ontology + bridge
- [ ] Reuse WoC core concepts

## Open Questions for Implementation

1. **Ontology hosting**: Where do the .ttl files live? In module or separate?
2. **Bridge execution**: Applied at emission or query time?
3. **Incremental updates**: How to handle file changes?
4. **Ontology evolution**: Versioning strategy for ontologies?

## Conclusion

This design provides the best of both worlds:
- **Structure**: Predefined ontologies satisfy ASIMOV's architecture
- **Flexibility**: Language-specific ontologies preserve semantics
- **Universality**: Bridge rules enable cross-language reasoning
- **Scalability**: Pattern works for any tree-sitter supported language

The key insight: We don't generate ontologies, we generate instances that conform to carefully designed, predefined ontologies. The bridge pattern handles the semantic mapping between language-specific and universal concepts.

---

*"From AST to WoC: Semantic bridges across the programming universe"*