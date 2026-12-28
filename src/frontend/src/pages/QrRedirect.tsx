import { useEffect, useRef, useState } from "react";
import { useGetQrForRedirect, useRecordQrClick } from "../hooks/useBackend";

type ViewState = "loading" | "redirecting" | "notfound" | "timeout";

function LoadingView({ redirecting }: { redirecting: boolean }) {
  return (
    <div
      data-ocid="qr-redirect.loading_state"
      className="flex flex-col items-center gap-5 text-center px-6"
    >
      <div className="relative h-16 w-16">
        <div className="absolute inset-0 rounded-full border-[3px] border-primary/20" />
        <div className="absolute inset-0 rounded-full border-[3px] border-primary border-t-transparent animate-spin" />
      </div>
      <div className="space-y-1">
        <p className="text-lg font-display font-semibold text-foreground tracking-tight">
          {redirecting ? "Redirecting…" : "Loading…"}
        </p>
        <p className="text-sm text-muted-foreground">
          Taking you to your destination
        </p>
      </div>
    </div>
  );
}

function ErrorView({ type }: { type: "notfound" | "timeout" }) {
  return (
    <div
      data-ocid="qr-redirect.error_state"
      className="flex flex-col items-center gap-6 text-center px-6 max-w-sm"
    >
      <div
        role="img"
        aria-label="Warning icon"
        className="h-16 w-16 rounded-full bg-destructive/10 flex items-center justify-center"
      >
        <svg
          xmlns="http://www.w3.org/2000/svg"
          className="h-8 w-8 text-destructive"
          viewBox="0 0 24 24"
          fill="none"
          stroke="currentColor"
          strokeWidth={2}
          strokeLinecap="round"
          strokeLinejoin="round"
          aria-hidden="true"
          focusable="false"
        >
          <path d="M10.29 3.86L1.82 18a2 2 0 001.71 3h16.94a2 2 0 001.71-3L13.71 3.86a2 2 0 00-3.42 0z" />
          <line x1="12" y1="9" x2="12" y2="13" />
          <line x1="12" y1="17" x2="12.01" y2="17" />
        </svg>
      </div>
      <div className="space-y-2">
        <h1 className="text-xl font-display font-bold text-foreground tracking-tight">
          {type === "notfound" ? "QR Code Not Found" : "Unable to Load Link"}
        </h1>
        <p className="text-sm text-muted-foreground leading-relaxed">
          {type === "notfound"
            ? "This link may be invalid or expired. Check that you have the correct link and try again."
            : "Unable to load this link right now. The app may be temporarily unavailable — please try again in a moment."}
        </p>
      </div>
      <a
        href="/"
        data-ocid="qr-redirect.link"
        className="inline-flex items-center gap-2 px-5 py-2.5 rounded-lg bg-primary text-primary-foreground text-sm font-medium transition-smooth hover:opacity-90 focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-ring"
      >
        Go to QR Code Generator
      </a>
    </div>
  );
}

export function QrRedirectPage({ id }: { id: string }) {
  const [viewState, setViewState] = useState<ViewState>("loading");
  const redirectedRef = useRef(false);

  const { data: qrData, isError, isSuccess } = useGetQrForRedirect(id);
  const recordClick = useRecordQrClick();

  // 15-second timeout — if still loading after that, show timeout error
  useEffect(() => {
    const timer = setTimeout(() => {
      setViewState((prev) => (prev === "loading" ? "timeout" : prev));
    }, 15_000);
    return () => clearTimeout(timer);
  }, []);

  // When query resolves, track click then redirect
  useEffect(() => {
    if (redirectedRef.current) return;

    if (isSuccess && qrData) {
      redirectedRef.current = true;
      setViewState("redirecting");
      // Fire-and-forget — must not block redirect
      recordClick.mutate(id);
      window.location.href = qrData.url;
    } else if (isSuccess && !qrData) {
      // Query succeeded but returned undefined → QR not found
      setViewState("notfound");
    } else if (isError) {
      setViewState("timeout");
    }
  }, [isSuccess, isError, qrData, id, recordClick.mutate]);

  return (
    <div
      data-ocid="qr-redirect.page"
      className="min-h-screen flex flex-col items-center justify-center bg-background"
    >
      {(viewState === "loading" || viewState === "redirecting") && (
        <LoadingView redirecting={viewState === "redirecting"} />
      )}
      {viewState === "notfound" && <ErrorView type="notfound" />}
      {viewState === "timeout" && <ErrorView type="timeout" />}
    </div>
  );
}
