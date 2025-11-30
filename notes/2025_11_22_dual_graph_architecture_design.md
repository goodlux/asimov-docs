# Dual Graph Architecture: RDF Structure + Vector Similarity

## Executive Summary

A novel architecture that separates structural relationships (RDF) from similarity relationships (vectors) while maintaining entity coherence through shared IDs. Instead of forcing embeddings into a graph structure, we use a flat entity table with embeddings as properties, linked back to the rich semantic graph.

## Core Insight

**Structure and similarity are fundamentally different types of relationships:**
- **Structure**: "Function A calls Function B" → Discrete, logical, queryable via SPARQL
- **Similarity**: "Function A is 0.95 similar to Function C" → Continuous, approximate, queryable via vector ops

Trying to model both in a single system compromises both. Instead, we maintain dual representations linked by entity IDs.

## Architecture

```
┌─────────────────────────────────────┐
│         Oxigraph (RDF)              │
│   Full semantic relationships       │
│   - Classes, properties, rules      │
│   - SPARQL queries                  │
│   - Reasoning/inference             │
└─────────────┬───────────────────────┘
              │ Entity IDs
              ↓
┌─────────────────────────────────────┐
│      Kuzu/DuckDB (Entities)         │
│   Single flat "entities" table      │
│   ┌──────────────────────────────┐  │
│   │ id  │ type │ embedding │ ... │  │
│   ├──────────────────────────────┤  │
│   │ e1  │ func │ [0.1,...] │     │  │
│   │ e2  │ var  │ [0.3,...] │     │  │
│   └──────────────────────────────┘  │
└─────────────────────────────────────┘
```

## The Entities Table Design

```sql
CREATE TABLE entities (
    -- Core fields
    id TEXT PRIMARY KEY,           -- Same as RDF @id
    entity_type TEXT NOT NULL,     -- Function, Variable, Class, etc.

    -- Embedding
    embedding FLOAT[],              -- Vector representation
    embedding_model TEXT,           -- Which model generated it
    embedding_timestamp TIMESTAMP,  -- When it was generated

    -- Optional linkages (sparse, most will be in RDF)
    parent_id TEXT,                 -- For hierarchical queries
    module_id TEXT,                 -- For scoping

    -- Cached properties from RDF (for performance)
    name TEXT,                      -- Human-readable name
    source_file TEXT,              -- Quick file lookup

    INDEX embedding_idx ON entities USING HNSW (embedding)
);
```

## Key Design Decisions

### 1. Flat Entity Structure
- **No graph relationships in Kuzu/DuckDB**
- Just entities with properties
- All relationships live in RDF

### 2. Minimal Linkages
- Only add links in entity table for performance-critical queries
- Example: parent_id for "find similar functions in same module"
- Everything else: join with RDF

### 3. Entity Type as Property
- Not separate tables per type
- Single table scales better for vector operations
- Type filtering is just a WHERE clause

## Query Patterns

### Pure Structure (Oxigraph)
```sparql
# Find all recursive functions
SELECT ?func ?name WHERE {
  ?func a code:Function ;
        code:name ?name ;
        code:calls ?func .
}
```

### Pure Similarity (Kuzu/DuckDB)
```sql
-- Find similar functions
SELECT id, entity_type, name,
       cosine_similarity(embedding, $target_embedding) as similarity
FROM entities
WHERE entity_type = 'function'
ORDER BY similarity DESC
LIMIT 10;
```

### Hybrid Queries (The Magic!)

#### Step 1: Get similar entities
```sql
-- In Kuzu/DuckDB
SELECT id FROM entities
WHERE entity_type = 'function'
  AND cosine_similarity(embedding, $target) > 0.8;
-- Returns: [func_123, func_456, func_789]
```

#### Step 2: Filter by structure
```sparql
# In Oxigraph
SELECT ?func ?name WHERE {
  VALUES ?func { <func_123> <func_456> <func_789> }
  ?func code:name ?name .

  # Structural constraint: doesn't call database
  FILTER NOT EXISTS {
    ?func code:calls ?db .
    ?db a database:Connection
  }
}
```

## Implementation Strategies

### Option 1: Application-Level Join
```python
class DualGraphQuery:
    def __init__(self, oxigraph, kuzu):
        self.rdf = oxigraph
        self.vector = kuzu

    def find_similar_pure_functions(self, target_embedding):
        # Step 1: Vector similarity
        similar = self.vector.query("""
            SELECT id FROM entities
            WHERE cosine_similarity(embedding, ?) > 0.8
        """, target_embedding)

        # Step 2: Structure filter
        ids = [s['id'] for s in similar]
        pure_funcs = self.rdf.query(f"""
            SELECT ?func WHERE {{
                VALUES ?func {{ {' '.join(ids)} }}
                ?func a code:Function .
                FILTER NOT EXISTS {{ ?func code:hasSideEffect true }}
            }}
        """)

        return pure_funcs
```

### Option 2: Virtual Graph Adapter
```python
class VirtualGraphAdapter:
    """Makes dual graph appear as single queryable system"""

    def query(self, hybrid_query):
        # Parse hybrid query language
        # Route to appropriate backend
        # Merge results
        pass
```

### Option 3: Materialized Views
```sql
-- Periodically sync common properties from RDF to entities table
UPDATE entities e
SET name = (
    SELECT name FROM rdf_cache r
    WHERE r.id = e.id
);
```

## Advantages Over Traditional Approaches

### vs. Embeddings in Property Graph
- **Better**: Specialized vector indexing (HNSW, etc.)
- **Better**: Can use optimized vector databases
- **Better**: RDF maintains semantic richness

### vs. Embeddings as RDF Properties
- **Better**: RDF stores aren't optimized for large vectors
- **Better**: Vector operations are native, not custom
- **Better**: Can scale independently

### vs. Separate Systems
- **Better**: Shared entity IDs maintain coherence
- **Better**: Can do hybrid queries
- **Better**: Single source of truth for entities

## Migration from Pure Kuzu

Since Kuzu is archived, consider:

### DuckDB Option
```sql
-- DuckDB with vss extension
INSTALL vss;
LOAD vss;

CREATE TABLE entities AS SELECT * FROM 'entities.parquet';
CREATE INDEX embedding_idx ON entities USING HNSW(embedding);
```

### PostgreSQL + pgvector Option
```sql
-- PostgreSQL with pgvector
CREATE EXTENSION vector;

CREATE TABLE entities (
    id TEXT PRIMARY KEY,
    embedding vector(768)
);

CREATE INDEX ON entities USING ivfflat (embedding vector_cosine_ops);
```

## Future Extensions

### 1. Multiple Embeddings
```sql
-- Different embeddings for different purposes
ALTER TABLE entities ADD
    code_embedding FLOAT[],      -- Code semantic similarity
    doc_embedding FLOAT[],        -- Documentation similarity
    usage_embedding FLOAT[];      -- Usage pattern similarity
```

### 2. Embedding Versioning
```sql
-- Track embedding evolution
CREATE TABLE embedding_history (
    entity_id TEXT,
    embedding FLOAT[],
    model TEXT,
    created_at TIMESTAMP
);
```

### 3. Cross-Modal Embeddings
```sql
-- Link code to images to docs
CREATE TABLE cross_modal (
    entity_id TEXT,
    image_embedding FLOAT[],
    unified_embedding FLOAT[]  -- CLIP-style joint space
);
```

## Conclusion

The dual graph architecture elegantly solves the structure vs. similarity problem by:
1. **Keeping structure in RDF** where it belongs (rich semantics, reasoning)
2. **Keeping vectors flat** where they perform best (specialized indexes)
3. **Linking via IDs** for hybrid queries

This is more than a workaround for Kuzu being archived - it's a principled separation of concerns that makes both subsystems better at their jobs.

---

*"Structure is discrete, similarity is continuous. Why force them into the same box?"*