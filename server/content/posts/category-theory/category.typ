#metadata((
  title: "a category",
  description: "definition of category",
  keywords: ("logic",),
  published: "2026-12-27",
  updated: none,
)) <meta>
#show math.equation.where(block: true): it => html.elem("div", attrs: (class: "equation"), it)

#title[a category]

= definition
a category is some $cal(C)$ that consists of the following components.

== objects
a collection of objects denoted $"ob"(cal(C))$.

== morphisms
for $A, B in "ob"(cal(C))$, a collection of morphisms from $A$ to $B$, denoted by $cal(C)(A, B)$. we call this collection a hom-class.

== composition
for $A, B, C in "ob"(cal(C))$, a family of maps (one per triple) between hom-classes
$
  cal(C)(A, B) times cal(C)(B, C) arrow.r cal(C)(A, C) \
  (f, g) arrow.r.bar g compose f.
$

== identity
for $A in "ob"(cal(C))$, an element $1_(A) in cal(C)(A, A)$.

= axioms
a category must satisfy axioms of associativity and identity.

== associativity
life is too short to write parentheses when composing morphisms, so we can save ourselves some time and enforce associativity.

for $f in cal(C)(A, B)$, $g in cal(C)(B, C)$, $h in cal(C)(C, D)$, we require $h compose (g compose f) = (h compose g) compose f$ so we can just write $h compose g compose f$.

== law of identity
an identity morphism does not affect composition.

for $f in cal(C)(A, B)$, we require $f = f compose 1_(A) = 1_(B) compose f$.

= examples
== haskell
```haskell
class Category cat where
  id :: cat a a
  compose :: cat b c -> cat a b -> cat a c
```

taking $"ob"(cal(C)) = "types in haskell"$ and $cal(C)(A, B) = A arrow.r B$, hom-classes form a category:
```haskell
-- objects are implicit
type HomClass = (->)

instance Category HomClass where
  id = \x -> x
  compose g f = g . f
```
