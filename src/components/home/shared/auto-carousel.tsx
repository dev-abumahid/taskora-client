import { cn } from "@/lib/utils";
import {
  useCallback,
  useEffect,
  useRef,
  useState,
  type ReactNode,
} from "react";
import { CarouselArrow } from "./carousel-arrow";

type AutoCarouselProps<T> = {
  items: T[];
  getKey: (item: T) => string;
  renderItem: (item: T) => ReactNode;
  /** Width classes for each slide, e.g. "w-[280px]". */
  itemClassName?: string;
  /** Auto-advance interval in ms. Paused on hover, focus and reduced motion. */
  interval?: number;
  ariaLabel: string;
  className?: string;
};

/**
 * Horizontal scroll-snap track that auto-advances one card at a time and
 * loops back to the start, with previous/next arrows.
 */
export function AutoCarousel<T>({
  items,
  getKey,
  renderItem,
  itemClassName,
  interval = 3000,
  ariaLabel,
  className,
}: AutoCarouselProps<T>) {
  const trackRef = useRef<HTMLUListElement>(null);
  const pausedRef = useRef(false);
  const [canScroll, setCanScroll] = useState({ previous: false, next: false });

  const updateArrows = useCallback(() => {
    const track = trackRef.current;
    if (!track) return;
    const maxScroll = track.scrollWidth - track.clientWidth;
    setCanScroll({
      previous: track.scrollLeft > 1,
      next: track.scrollLeft < maxScroll - 1,
    });
  }, []);

  const scrollByCard = useCallback((direction: 1 | -1) => {
    const track = trackRef.current;
    const card = track?.firstElementChild as HTMLElement | null;
    if (!track || !card) return;
    const gap = parseFloat(getComputedStyle(track).columnGap) || 0;
    track.scrollBy({
      left: direction * (card.offsetWidth + gap),
      behavior: "smooth",
    });
  }, []);

  useEffect(() => {
    const track = trackRef.current;
    if (!track) return;
    updateArrows();
    const observer = new ResizeObserver(updateArrows);
    observer.observe(track);
    return () => observer.disconnect();
  }, [items, updateArrows]);

  useEffect(() => {
    const reducedMotion = window.matchMedia(
      "(prefers-reduced-motion: reduce)",
    ).matches;
    if (reducedMotion || items.length < 2) return;

    const timer = window.setInterval(() => {
      const track = trackRef.current;
      if (!track || pausedRef.current || document.hidden) return;
      const atEnd =
        track.scrollLeft >= track.scrollWidth - track.clientWidth - 1;
      if (atEnd) {
        track.scrollTo({ left: 0, behavior: "smooth" });
      } else {
        scrollByCard(1);
      }
    }, interval);
    return () => window.clearInterval(timer);
  }, [interval, items.length, scrollByCard]);

  const pause = () => (pausedRef.current = true);
  const resume = () => (pausedRef.current = false);

  return (
    <div
      className={cn("relative", className)}
      onMouseEnter={pause}
      onMouseLeave={resume}
      onFocus={pause}
      onBlur={resume}
    >
      <ul
        ref={trackRef}
        aria-label={ariaLabel}
        onScroll={updateArrows}
        className="no-scrollbar flex snap-x snap-mandatory gap-4 overflow-x-auto scroll-smooth px-1 py-3"
      >
        {items.map((item) => (
          <li
            key={getKey(item)}
            className={cn("shrink-0 snap-start", itemClassName)}
          >
            {renderItem(item)}
          </li>
        ))}
      </ul>
      <CarouselArrow
        direction="previous"
        visible={canScroll.previous}
        onClick={() => scrollByCard(-1)}
      />
      <CarouselArrow
        direction="next"
        visible={canScroll.next}
        onClick={() => scrollByCard(1)}
      />
    </div>
  );
}
