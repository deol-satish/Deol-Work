# RxJS in Angular - Quick Overview

Core RxJS concepts and how Angular uses them (HTTP, reactive forms, routing). From `Misc/Tutorials Imp Info/Angular Rxjs` (2025).

**RxJS (Reactive Extensions for JavaScript)** handles asynchronous and event-based data with **Observables**. Angular uses it for HTTP requests, router events and form value changes.

## Core concepts

### Observable

A stream that emits values over time - like a promise that can emit many values, not one.

```typescript
import { Observable } from 'rxjs';

const obs = new Observable<string>(observer => {
  observer.next('Hello');
  observer.next('RxJS!');
  observer.complete();
});

obs.subscribe({
  next: val => console.log(val),
  complete: () => console.log('Done')
});
```

### Observer

What happens on each emission:

- `next` - a new value arrives
- `error` - an error occurs
- `complete` - the stream finishes

### Subscription

`subscribe()` starts the stream; `unsubscribe()` stops it. Unsubscribe in components to avoid memory leaks.

```typescript
const sub = obs.subscribe(value => console.log(value));
sub.unsubscribe();
```

### Operators

Transform or filter the stream inside `pipe()`:

- `map()` - transform values
- `filter()` - drop unwanted values
- `mergeMap()`, `switchMap()` - flatten nested Observables (`switchMap` cancels the previous inner stream)
- `debounceTime()` - wait for a pause before emitting

```typescript
import { of, map, filter } from 'rxjs';

of(1, 2, 3, 4)
  .pipe(
    filter(x => x % 2 === 0),
    map(x => x * 10)
  )
  .subscribe(console.log); // 20, 40
```

## RxJS in Angular

### HttpClient

```typescript
this.http.get<User[]>('https://api.example.com/users')
  .pipe(map(users => users.filter(u => u.active)))
  .subscribe(activeUsers => console.log(activeUsers));
```

### Reactive forms

```typescript
this.form.get('search')?.valueChanges
  .pipe(debounceTime(300))
  .subscribe(value => console.log('Searching:', value));
```

### Routing

```typescript
this.route.params.subscribe(params => console.log(params['id']));
```

## Best practices

- Always clean up subscriptions: `takeUntil(destroy$)`, `takeUntilDestroyed()`, the `async` pipe, or `Subscription` cleanup in `ngOnDestroy`.
- Prefer the `async` pipe in templates; it subscribes and unsubscribes for you:

  ```html
  <div *ngIf="data$ | async as data">{{ data }}</div>
  ```

- Combine streams with operators instead of nesting `subscribe()` calls.
