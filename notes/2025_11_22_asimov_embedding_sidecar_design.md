# ASIMOV Embedding Sidecar: Multi-Modal Neurosemantic Architecture

## Executive Summary

An embedding sidecar for ASIMOV that maintains multiple embedding types per entity, enabling multi-modal similarity search while preserving lightweight graph associations. Uses Kuzu/DuckDB for property-graph-style embedding storage with basic linkages, complementing Oxigraph's rich semantic relationships.

## Core Innovation: Multiple Embeddings Per Entity

Each entity can have multiple embedding representations:
- **Semantic**: What it means (text-based)
- **Structural**: How it's shaped (AST-based)
- **Behavioral**: What it does (execution traces)
- **Visual**: How it looks (for images/diagrams)
- **Contextual**: Where it's used (usage patterns)

## Database Comparison

### Milvus
**Pros:**
- Purpose-built for vectors
- Billion-scale support
- Multiple index types (IVF, HNSW, DiskANN)
- GPU acceleration

**Cons:**
- No graph capabilities
- Separate system to manage
- Less flexible for hybrid queries

### Kuzu (Despite being archived!)
**Pros:**
- Graph + properties in one system
- Multiple embeddings as properties
- Can maintain lightweight associations
- Cypher queries

**Cons:**
- Archived project (risk)
- Not optimized for vector ops
- Limited vector index support

### DuckDB (Recommended!)
**Pros:**
- **Embedded** (no server)
- **VSS extension** for vectors
- **Fast** columnar storage
- **Multiple embeddings** as columns
- **Graph-like** via recursive CTEs
- **Active development**

**Cons:**
- Not a true graph database
- Need to model relationships as tables

## Architecture with DuckDB

```sql
-- Main entities table
CREATE TABLE entities (
    -- Identity
    id TEXT PRIMARY KEY,                    -- RDF @id
    entity_type TEXT NOT NULL,              -- Function, Class, Variable
    name TEXT,                               -- Human-readable

    -- Multiple embeddings!
    semantic_embedding FLOAT[768],          -- text-embedding-ada-002
    structural_embedding FLOAT[512],        -- code2vec style
    behavioral_embedding FLOAT[256],        -- execution trace
    doc_embedding FLOAT[768],               -- from docstring/comments

    -- Metadata
    last_updated TIMESTAMP,
    source_file TEXT,

    -- Lightweight hierarchy (for fast queries)
    parent_id TEXT,                         -- Direct parent
    module_id TEXT,                         -- Module membership

    -- Vector indexes (VSS extension)
    INDEX idx_semantic USING HNSW (semantic_embedding),
    INDEX idx_structural USING HNSW (structural_embedding),
    INDEX idx_behavioral USING HNSW (behavioral_embedding)
);

-- Lightweight associations (not full semantics!)
CREATE TABLE associations (
    source_id TEXT,
    target_id TEXT,
    association_type TEXT,  -- 'similar', 'related', 'cluster'
    confidence FLOAT,
    embedding_type TEXT,    -- which embedding found this
    PRIMARY KEY (source_id, target_id, association_type)
);

-- Embedding model metadata
CREATE TABLE embedding_models (
    embedding_type TEXT PRIMARY KEY,
    model_name TEXT,
    model_version TEXT,
    dimensions INTEGER,
    last_trained TIMESTAMP
);
```

## Multi-Embedding Patterns

### 1. Semantic Embedding (Meaning)
```python
# Generated from: names, docstrings, comments
semantic_embed = model.encode(f"""
    Function: {func.name}
    Documentation: {func.docstring}
    Comments: {func.inline_comments}
""")
```

### 2. Structural Embedding (Shape)
```python
# Generated from: AST structure
structural_embed = code2vec.encode(ast_tree)
# Or tree-based: tree_lstm.encode(ast)
```

### 3. Behavioral Embedding (Action)
```python
# Generated from: execution traces, test coverage
behavioral_embed = trace2vec.encode([
    "open_file", "read_data", "parse_json", "return_dict"
])
```

### 4. Contextual Embedding (Usage)
```python
# Generated from: where/how it's called
context_embed = model.encode(calling_contexts)
```

## Query Patterns

### Single Embedding Query
```sql
-- Find semantically similar functions
SELECT id, name,
       cosine_similarity(semantic_embedding, ?) as sim
FROM entities
WHERE entity_type = 'Function'
ORDER BY sim DESC
LIMIT 10;
```

### Multi-Embedding Fusion
```sql
-- Combine multiple similarities
SELECT id, name,
       0.5 * cosine_similarity(semantic_embedding, ?1) +
       0.3 * cosine_similarity(structural_embedding, ?2) +
       0.2 * cosine_similarity(behavioral_embedding, ?3) as combined_sim
FROM entities
WHERE entity_type = 'Function'
ORDER BY combined_sim DESC;
```

### Cross-Modal Search
```sql
-- Find code that matches an image's embedding
SELECT code.id, code.name
FROM entities code, entities img
WHERE img.id = ?
  AND cosine_similarity(code.doc_embedding, img.visual_embedding) > 0.8;
```

### Association Traversal
```sql
-- Find clusters of related entities
WITH RECURSIVE cluster AS (
    SELECT target_id as id, 1 as depth
    FROM associations
    WHERE source_id = ? AND association_type = 'cluster'

    UNION ALL

    SELECT a.target_id, c.depth + 1
    FROM cluster c
    JOIN associations a ON c.id = a.source_id
    WHERE a.association_type = 'cluster' AND c.depth < 3
)
SELECT DISTINCT id FROM cluster;
```

## Hybrid Queries with Oxigraph

### Pattern: Structure + Similarity
```python
class HybridQuery:
    def find_similar_pure_functions(self, target_id):
        # Step 1: Get embeddings from DuckDB
        embeddings = duckdb.query(f"""
            SELECT semantic_embedding, structural_embedding
            FROM entities WHERE id = '{target_id}'
        """).fetchone()

        # Step 2: Find similar entities
        similar = duckdb.query("""
            SELECT id FROM entities
            WHERE cosine_similarity(semantic_embedding, ?) > 0.8
               OR cosine_similarity(structural_embedding, ?) > 0.85
        """, embeddings)

        # Step 3: Filter by RDF properties
        pure_functions = oxigraph.query(f"""
            SELECT ?func WHERE {{
                VALUES ?func {{ {similar.ids} }}
                ?func a code:Function .
                ?func code:isPure true .
            }}
        """)

        return pure_functions
```

### Pattern: Inductive Learning
```python
def induce_property(examples: List[str], property: str):
    """Given examples with a property, find others that should have it"""

    # Get embeddings of examples
    example_embeds = duckdb.query("""
        SELECT semantic_embedding, structural_embedding, behavioral_embedding
        FROM entities WHERE id IN ({})
    """.format(','.join(examples)))

    # Find centroid of examples
    semantic_centroid = np.mean([e[0] for e in example_embeds])
    structural_centroid = np.mean([e[1] for e in example_embeds])

    # Find similar entities
    candidates = duckdb.query("""
        SELECT id,
               cosine_similarity(semantic_embedding, ?) as sem_sim,
               cosine_similarity(structural_embedding, ?) as struct_sim
        FROM entities
        WHERE entity_type = 'Function'
          AND id NOT IN ({})
        HAVING sem_sim > 0.85 AND struct_sim > 0.85
    """, semantic_centroid, structural_centroid, examples)

    # Store associations
    for candidate in candidates:
        duckdb.execute("""
            INSERT INTO associations
            VALUES (?, ?, 'induced_property', ?, 'multi_embedding')
        """, candidate.id, property, candidate.confidence)
```

## Implementation Pipeline

### 1. Embedding Generation Module
```rust
// asimov-embedding-generator
impl EmbeddingGenerator {
    fn process_entity(&self, entity: &Entity) -> MultiEmbedding {
        MultiEmbedding {
            id: entity.id,
            semantic: self.semantic_model.encode(&entity.text),
            structural: self.structural_model.encode(&entity.ast),
            behavioral: self.behavioral_model.encode(&entity.traces),
            doc: self.doc_model.encode(&entity.documentation),
        }
    }
}
```

### 2. Sidecar Service
```yaml
# docker-compose.yml
services:
  duckdb-sidecar:
    image: asimov/embedding-sidecar
    volumes:
      - ./embeddings.db:/data/embeddings.db
    ports:
      - "8080:8080"

  oxigraph:
    image: oxigraph/oxigraph
    ports:
      - "7878:7878"

  sync-service:
    image: asimov/rdf-embedding-sync
    environment:
      - OXIGRAPH_URL=http://oxigraph:7878
      - DUCKDB_PATH=/data/embeddings.db
```

### 3. Update Strategy
```python
class EmbeddingSyncService:
    def on_rdf_change(self, change):
        """When RDF changes, update embeddings"""
        if change.type == 'INSERT':
            entity = self.extract_entity(change.subject)
            embeddings = self.generate_embeddings(entity)
            self.duckdb.insert_embeddings(embeddings)

    def on_embedding_similarity(self, similar_pairs):
        """When high similarity found, suggest RDF relationship"""
        for a, b, similarity in similar_pairs:
            if similarity > 0.95:
                self.suggest_rdf_link(a, b, confidence=similarity)
```

## Advanced Patterns

### Embedding Algebra
```sql
-- Find the "difference" between two code patterns
SELECT id, name
FROM entities
WHERE cosine_similarity(
    structural_embedding,
    -- Vector arithmetic: func_a - func_b + func_c
    (SELECT structural_embedding FROM entities WHERE id = 'func_a') -
    (SELECT structural_embedding FROM entities WHERE id = 'func_b') +
    (SELECT structural_embedding FROM entities WHERE id = 'func_c')
) > 0.8;
```

### Time-Aware Embeddings
```sql
-- Track embedding drift over time
CREATE TABLE embedding_history (
    entity_id TEXT,
    timestamp TIMESTAMP,
    semantic_embedding FLOAT[768],
    drift_from_previous FLOAT
);

-- Find entities that changed meaning
SELECT entity_id,
       AVG(drift_from_previous) as avg_drift
FROM embedding_history
WHERE timestamp > now() - interval '30 days'
GROUP BY entity_id
HAVING avg_drift > 0.3;
```

### Cross-Language Alignment
```sql
-- Align Python and JavaScript functions
CREATE TABLE cross_language_alignment (
    python_id TEXT,
    javascript_id TEXT,
    alignment_score FLOAT,
    PRIMARY KEY (python_id, javascript_id)
);

-- Find equivalent functions across languages
INSERT INTO cross_language_alignment
SELECT p.id, j.id,
       cosine_similarity(p.semantic_embedding, j.semantic_embedding)
FROM entities p, entities j
WHERE p.entity_type = 'PythonFunction'
  AND j.entity_type = 'JavaScriptFunction'
  AND cosine_similarity(p.semantic_embedding, j.semantic_embedding) > 0.9;
```

## Benefits of Multi-Embedding Approach

1. **Richer Similarity**: Different aspects of similarity (meaning vs structure vs behavior)
2. **Explainable Matches**: "Similar because of structure, not semantics"
3. **Robust to Refactoring**: Semantic stays same even if structure changes
4. **Cross-Modal Reasoning**: Connect code to docs to images
5. **Inductive Power**: Multiple signals increase confidence

## Comparison: Property Graph vs Pure Vector DB

| Feature | Property Graph (DuckDB) | Pure Vector (Milvus) |
|---------|------------------------|---------------------|
| Multiple embeddings | ✅ As columns | ⚠️ Multiple collections |
| Lightweight associations | ✅ Via tables | ❌ External |
| Hybrid queries | ✅ SQL + vectors | ⚠️ Need adapter |
| Embedded deployment | ✅ | ❌ Server required |
| Scale | Millions | Billions |
| Maintenance | Low | Higher |

## Conclusion

The multi-embedding sidecar with DuckDB provides:
- **Multiple perspectives** on each entity
- **Lightweight associations** without full RDF complexity
- **Fast hybrid queries** combining structure and similarity
- **Inductive reasoning** from multiple embedding signals

This creates a true neurosemantic system where symbolic (Oxigraph) and continuous (embeddings) representations work together, each playing to their strengths.

---

*"One entity, many embeddings, infinite insights"*