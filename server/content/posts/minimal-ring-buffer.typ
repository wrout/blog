#metadata((
  title: "a minimal ring buffer",
  description: "one ring to rule them all",
  keywords: ("plt", "logic"),
  published: "2026-12-04",
  updated: none,
)) <meta>
#show math.equation.where(block: true): it => html.elem("div", attrs: (class: "equation"), it)

#title[a minimal ring buffer]

= idea
i like ring buffers. you like ring buffers. lets write something minimal.

we omit some of the finer details;
- error handling
- generic storage
- generic elements
- api completeness

= implementation
== sizing
we define a macro, `RING_BUFFER_SIZE`, with a default value that users can override (all ring buffers will have the same size).
```C
// RING_BUFFER_SIZE is invariantly a power of two
#ifndef RING_BUFFER_SIZE
#define RING_BUFFER_SIZE (64)
#endif
```

== api
=== struct
```C
struct ring_buffer {
  size_t head, tail;
  int buffer[RING_BUFFER_SIZE];
};
```

the buffer is stored inline. we only need to reason about a single region in memory, but the ring buffer is expensive to copy. we leave indirection up to the caller.

the tail and head will represent the point of removal and insertion, respectively.

=== constructor
```C
void ring_buffer_init(struct ring_buffer *rb) {
  assert(rb);
  rb->head = 0;
  rb->tail = 0;
}
```

we are constructing `rb` in-place. the caller is responsible for storage/location.

=== push
```C
void ring_buffer_push(struct ring_buffer *rb, int elem) {
  assert(rb);
  if ((rb->head - rb->tail) >= RING_BUFFER_SIZE) {
    // buffer full
    exit(1);
  }
  rb->buffer[rb->head & (RING_BUFFER_SIZE-1)] = elem;
  rb->head += 1;
}
```

`ring_buffer_push` must handle the case that the ring buffer is full. as the length of the ring buffer is given by `head - tail`, we check when `(head - tail) == RING_BUFFER_SIZE` (`== RING_BUFFER_SIZE` is sufficient, but it costs nothing to use `>= RING_BUFFER_SIZE`).

the head and tail are arbitrary numbers; the difference between them is the length, and each slots position is its index taken modulo `RING_BUFFER_SIZE`.

our `RING_BUFFER_SIZE` is a power of two, so we use `RING_BUFFER_SIZE - 1` as a mask in lieu of modulo.

head increases monotonically, until it overflows. overflow is well-defined for unsigned integers. which is one reason why we use `size_t` to store head (and tail).

=== pull
```C
int ring_buffer_pull(struct ring_buffer *rb) {
  assert(rb);
  if (rb->head == rb->tail) {
    // buffer empty
    exit(1);
  }
  int elem = rb->buffer[rb->tail & (RING_BUFFER_SIZE-1)];
  rb->tail += 1;
  return elem;
}
```

`ring_buffer_pull` must handle the case that the ring buffer is empty. as the length of the buffer is given by `head - tail`, we check when `head - tail == 0`, or `head == tail`.

we use the same tricks we used for push.

== demonstration
=== stack storage
```C
int main(int argc, char *argv[]) {
  (void)argc;
  (void)argv;
  
  // uninitialized stack memory
  struct ring_buffer stack_rb;
  // constructor initializes in-place
  ring_buffer_init(&stack_rb);
  
  ring_buffer_push(&stack_rb, 42);
  const int item = ring_buffer_pull(&stack_rb);
  assert(item == 42);

  return 0;
}
```
=== heap storage
```C
int main(int argc, char *argv[]) {
  (void)argc;
  (void)argv;

  // uninitialized heap memory
  // - buffer stored inline, we can easily construct the ring buffer on the heap
  struct ring_buffer *heap_rb = malloc(sizeof(struct ring_buffer));
  assert(heap_rb);
  // constructor initializes in-place
  ring_buffer_init(heap_rb);

  ring_buffer_push(heap_rb, 42);
  const int item = ring_buffer_pull(heap_rb);
  assert(item == 42);

  free(heap_rb);

  return 0;
}
```
