# Bidirectional Neurosymbolic Reasoning: Embeddings ↔ Logic

## Executive Summary

A novel reasoning architecture where inductive patterns discovered through embeddings trigger deductive reasoning chains, and logical inference uses embedding similarity to guide its search space. This creates a true neurosymbolic reasoning engine that combines the pattern recognition of neural approaches with the rigor of symbolic logic.

## Core Innovation: Reasoning Feedback Loops

```
Embeddings → Hypotheses → Logic Rules → New Facts → New Embeddings
     ↑                                                      ↓
     └──────────────────Feedback Loop──────────────────────┘
```

## Bidirectional Reasoning Patterns

### Pattern 1: Inductive → Deductive
**"Similar things trigger logical exploration"**

```python
def inductive_to_deductive_reasoning(entity):
    # Step 1: Find similar entities via embeddings
    similar = embedding_search(entity, k=10, threshold=0.85)

    # Step 2: Discover what properties they share
    shared_properties = sparql(f"""
        SELECT ?prop (COUNT(*) as ?count) WHERE {{
            VALUES ?entity {{ {similar} }}
            ?entity ?prop ?value
        }}
        GROUP BY ?prop
        HAVING ?count > {len(similar) * 0.8}
    """)

    # Step 3: Apply deductive rules based on shared properties
    for prop in shared_properties:
        triggered_rules = reasoner.find_rules_with_premise(prop)
        for rule in triggered_rules:
            # Apply rule to original entity
            new_facts = reasoner.apply_rule(rule, entity)
            yield new_facts
```

**Example:**
1. Find functions similar to `validate_email()`
2. Discover they all have property `:performs_validation`
3. Trigger rule: "If X performs_validation, then X should_handle_errors"
4. Infer: `validate_email() should_handle_errors`

### Pattern 2: Deductive → Inductive
**"Logic guides where to look for patterns"**

```python
def deductive_to_inductive_reasoning(rule):
    # Step 1: Find entities that satisfy rule premises
    matching_entities = sparql(f"""
        SELECT ?entity WHERE {{
            {rule.premise_pattern}
        }}
    """)

    # Step 2: Get their embeddings
    embeddings = get_embeddings(matching_entities)

    # Step 3: Find the "semantic center" of rule satisfaction
    rule_prototype = compute_centroid(embeddings)

    # Step 4: Find other entities near this prototype
    candidates = embedding_search_by_vector(rule_prototype)

    # Step 5: Test if they should have the rule's conclusion
    for candidate in candidates:
        confidence = cosine_similarity(candidate.embedding, rule_prototype)
        suggest_inference(candidate, rule.conclusion, confidence)
```

**Example:**
1. Rule: "Functions that open files should close them"
2. Find all functions with `:opens_file` property
3. Compute embedding centroid of these functions
4. Find functions near this centroid
5. Suggest they might also need `:closes_file`

## Advanced Reasoning Patterns

### Pattern 3: Embedding-Weighted Logic
**"Similarity affects inference confidence"**

```python
class EmbeddingAwareReasoner:
    def apply_rule_with_confidence(self, rule, entity):
        """Apply logical rule with embedding-based confidence"""

        # Traditional logic: Does entity match premises?
        logical_match = self.check_premises(rule, entity)

        if not logical_match:
            return None

        # Get exemplar entities that this rule worked for
        exemplars = self.get_rule_exemplars(rule)

        # How similar is our entity to typical rule applications?
        similarity_scores = [
            cosine_similarity(entity.embedding, ex.embedding)
            for ex in exemplars
        ]
        neural_confidence = np.mean(similarity_scores)

        # Combine logical certainty with neural confidence
        if logical_match.certainty == 1.0:  # Deductive
            final_confidence = 0.7 + 0.3 * neural_confidence
        else:  # Inductive
            final_confidence = logical_match.certainty * neural_confidence

        return Inference(
            entity=entity,
            conclusion=rule.conclusion,
            confidence=final_confidence,
            explanation=f"Logic: {logical_match.certainty}, Neural: {neural_confidence}"
        )
```

### Pattern 4: Analogical Reasoning
**"Transfer patterns from one domain to another"**

```python
def analogical_transfer(source_pattern, target_domain):
    """Transfer reasoning pattern from source to target domain"""

    # Step 1: Understand the pattern structure
    pattern_structure = sparql(f"""
        SELECT ?s ?p ?o WHERE {{
            {source_pattern}
        }}
    """)

    # Step 2: Find embedding transformation
    source_embeddings = get_pattern_embeddings(source_pattern)
    target_prototype = get_domain_prototype(target_domain)

    # Step 3: Transform pattern to target domain
    transformation = learn_embedding_transform(
        source_embeddings,
        target_prototype
    )

    # Step 4: Find target entities that fit transformed pattern
    target_candidates = embedding_search(
        transformation.apply(source_embeddings)
    )

    # Step 5: Apply analogous reasoning
    for candidate in target_candidates:
        analogous_facts = apply_pattern_structure(
            pattern_structure,
            candidate,
            transformation
        )
        yield analogous_facts
```

### Pattern 5: Abductive Hypothesis Generation
**"What would explain these similarities?"**

```python
def abductive_reasoning(similar_entities):
    """Generate hypotheses to explain why entities are similar"""

    # Step 1: Confirm they're similar in embedding space
    embedding_cluster = verify_cluster(similar_entities)

    if not embedding_cluster.is_tight:
        return None

    # Step 2: Find what RDF properties they DON'T share
    missing_properties = sparql(f"""
        SELECT ?prop WHERE {{
            # Properties some have but not all
            {{
                SELECT ?prop (COUNT(*) as ?count) WHERE {{
                    VALUES ?entity {{ {similar_entities} }}
                    ?entity ?prop ?value
                }}
                GROUP BY ?prop
                HAVING ?count > 0 AND ?count < {len(similar_entities)}
            }}
        }}
    """)

    # Step 3: Generate hypothesis
    hypothesis = f"""
        HYPOTHESIS: Entities {similar_entities} form a cluster because
        they share an implicit property not captured in RDF.

        Evidence:
        - Embedding similarity: {embedding_cluster.avg_similarity}
        - Missing explicit connection: {missing_properties}

        Suggested new property: :{embedding_cluster.suggested_name}
    """

    # Step 4: Test hypothesis
    test_entities = find_entities_with_properties(missing_properties)
    if are_similar(test_entities):
        hypothesis.confidence = 'HIGH'

    return hypothesis
```

## Implementation: Hybrid Inference Engine

```python
class NeurosymbolicInferenceEngine:
    def __init__(self, rdf_store, embedding_store, reasoner):
        self.rdf = rdf_store
        self.embeddings = embedding_store
        self.reasoner = reasoner

        # Bidirectional triggers
        self.register_triggers()

    def register_triggers(self):
        """Setup bidirectional reasoning triggers"""

        # When embeddings find cluster → trigger logic
        self.embeddings.on_cluster_detected(
            lambda cluster: self.explore_cluster_logic(cluster)
        )

        # When logic finds pattern → trigger embedding search
        self.reasoner.on_pattern_detected(
            lambda pattern: self.explore_pattern_embeddings(pattern)
        )

        # When new facts added → update embeddings
        self.rdf.on_facts_added(
            lambda facts: self.update_embeddings(facts)
        )

    def reason_about(self, entity):
        """Full neurosymbolic reasoning"""

        results = {
            'deductive': [],
            'inductive': [],
            'abductive': [],
            'confidence_scores': {}
        }

        # Parallel reasoning paths
        with ThreadPoolExecutor() as executor:
            # Path 1: Traditional deduction
            deductive_future = executor.submit(
                self.reasoner.deduce, entity
            )

            # Path 2: Embedding-guided induction
            inductive_future = executor.submit(
                self.embedding_induction, entity
            )

            # Path 3: Hybrid abduction
            abductive_future = executor.submit(
                self.abductive_hypotheses, entity
            )

            # Combine results
            results['deductive'] = deductive_future.result()
            results['inductive'] = inductive_future.result()
            results['abductive'] = abductive_future.result()

        # Cross-validate between reasoning modes
        validated = self.cross_validate_inferences(results)

        return validated

    def cross_validate_inferences(self, results):
        """Validate inferences across reasoning modes"""

        validated = []

        for inference in results['inductive']:
            # Check if deduction supports it
            deductive_support = any(
                d.implies(inference) for d in results['deductive']
            )

            # Check embedding confidence
            embedding_confidence = self.get_embedding_confidence(inference)

            # Combine evidences
            if deductive_support:
                inference.confidence *= 1.5  # Boost

            if embedding_confidence > 0.9:
                inference.confidence *= 1.2

            validated.append(inference)

        return validated
```

## Query Language Extensions

### SPARQL + Embeddings
```sparql
PREFIX emb: <http://embeddings.ai/>
PREFIX sim: <http://similarity.ai/>

# Find entities logically related AND semantically similar
SELECT ?entity ?confidence WHERE {
    ?entity a :Function .
    ?entity :calls :database_connection .

    # Extension: embedding constraint
    FILTER(emb:similarity(?entity, :target_function) > 0.8)

    # Extension: use embedding for confidence
    BIND(emb:similarity(?entity, :target_function) AS ?confidence)
}
ORDER BY DESC(?confidence)
```

### Cypher + Vectors (for DuckDB/Kuzu style)
```sql
-- Find paths weighted by both structure and similarity
WITH RECURSIVE reasoning_path AS (
    -- Start with high-similarity entities
    SELECT target_id as node,
           1 as depth,
           cosine_similarity(embedding, $target_embedding) as confidence
    FROM entities
    WHERE cosine_similarity(embedding, $target_embedding) > 0.8

    UNION ALL

    -- Follow associations, degrading confidence
    SELECT a.target_id,
           r.depth + 1,
           r.confidence * 0.9 * a.confidence
    FROM reasoning_path r
    JOIN associations a ON r.node = a.source_id
    WHERE r.depth < 5
      AND r.confidence > 0.5
)
SELECT * FROM reasoning_path
ORDER BY confidence DESC;
```

## Real-World Applications

### 1. Code Understanding
```python
# "This function looks like a validator but isn't marked as one"
similar_validators = find_similar(unknown_func, known_validators)
if avg_similarity > 0.9:
    # Trigger rule: validators should have error handling
    apply_validator_rules(unknown_func)
```

### 2. Scientific Discovery
```python
# "These proteins cluster together but we don't know why"
protein_cluster = find_embedding_cluster(proteins)
shared_properties = find_shared_rdf_properties(protein_cluster)
missing_link = abductive_reasoning(protein_cluster, shared_properties)
# → "They might share an unknown binding site"
```

### 3. Security Analysis
```python
# "This code pattern often leads to vulnerabilities"
vulnerable_pattern_embedding = learn_pattern(known_vulnerabilities)
at_risk = find_similar_patterns(codebase, vulnerable_pattern_embedding)
for code in at_risk:
    apply_security_rules(code, confidence=similarity_score)
```

## Benefits of Bidirectional Reasoning

1. **Robustness**: Multiple reasoning paths cross-validate each other
2. **Discovery**: Find patterns not explicitly encoded in rules
3. **Efficiency**: Embeddings guide logical search space
4. **Adaptability**: Learn new patterns without writing rules
5. **Explainability**: Can trace both neural and symbolic paths

## Conclusion

Bidirectional neurosymbolic reasoning represents a fundamental advance in AI reasoning:

- **Inductive** (embeddings) generates hypotheses
- **Deductive** (logic) validates and extends them
- **Abductive** (hybrid) explains why patterns exist

This creates a reasoning system that is both rigorous and creative, combining the best of neural and symbolic AI.

---

*"When patterns meet logic, intelligence emerges"*