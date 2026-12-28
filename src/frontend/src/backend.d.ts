import type { Principal } from "@icp-sdk/core/principal";
export interface Some<T> {
    __kind__: "Some";
    value: T;
}
export interface None {
    __kind__: "None";
}
export type Option<T> = Some<T> | None;
export type Timestamp = bigint;
export interface EmailSignup {
    email: string;
    signedUpAt: Timestamp;
    firstName: string;
}
export interface PaymentRecord {
    userId: UserId;
    timestamp: Timestamp;
    amountE8s: bigint;
}
export interface DripEmailLog {
    subscriberEmail: string;
    templateId: bigint;
    sentAt: Timestamp;
    versionSent: bigint;
}
export interface TickerMessage {
    id: string;
    message: string;
}
export interface DripTemplate {
    id: bigint;
    htmlBody: string;
    subject: string;
    name: string;
    version: bigint;
    updatedAt: Timestamp;
    delayMinutes: bigint;
}
export type UserId = Principal;
export interface DayStat {
    date: string;
    count: bigint;
}
export interface StylePreset {
    id: string;
    userId: UserId;
    name: string;
    logoData?: string;
    dotColor: string;
    bgColor: string;
}
export interface UserStat {
    total: bigint;
    userId: string;
}
export interface QrEntry {
    id: string;
    url: string;
    compositeImage?: string;
    userId: UserId;
    generatedAt: Timestamp;
    shareId: string;
    notes: string;
}
export interface backendInterface {
    addTickerMessage(message: string): Promise<{
        __kind__: "ok";
        ok: TickerMessage;
    } | {
        __kind__: "err";
        err: string;
    }>;
    broadcastToSubscribers(subject: string, body: string): Promise<string>;
    /**
     * / First caller claims admin permanently.
     */
    claimAdmin(): Promise<boolean>;
    deleteQrEntry(entryId: string): Promise<boolean>;
    deleteStylePreset(id: string): Promise<boolean>;
    deleteTickerMessage(id: string): Promise<boolean>;
    getAdminPrincipal(): Promise<Principal | null>;
    getAdminStats(): Promise<Array<DayStat>>;
    getAllUserStats(): Promise<Array<UserStat>>;
    getAnalyticsAccess(): Promise<boolean>;
    /**
     * / Admin query — returns recent cron error log entries for debugging.
     */
    getCronErrorLog(): Promise<Array<string>>;
    getDripEmailLog(): Promise<Array<DripEmailLog>>;
    getDripTemplates(): Promise<Array<DripTemplate>>;
    getEmailSignups(): Promise<Array<EmailSignup>>;
    getMyClickCounts(): Promise<Array<[string, bigint]>>;
    getMyQrEntries(): Promise<Array<QrEntry>>;
    getMyStats(): Promise<Array<DayStat>>;
    getPaymentLedger(): Promise<Array<PaymentRecord>>;
    getQrForRedirect(shareId: string): Promise<{
        url: string;
        entryId: string;
    } | null>;
    getStylePresets(): Promise<Array<StylePreset>>;
    getTickerMessages(): Promise<Array<TickerMessage>>;
    http_request(req: {
        url: string;
        method: string;
        body: Uint8Array;
        headers: Array<[string, string]>;
    }): Promise<{
        body: Uint8Array;
        headers: Array<[string, string]>;
        upgrade?: boolean;
        streaming_strategy?: {
            __kind__: "Callback";
            Callback: {
                token: Uint8Array;
                callback: [Principal, string];
            };
        };
        status_code: number;
    }>;
    recordQrClick(shareId: string): Promise<void>;
    removeEmailSignup(email: string): Promise<boolean>;
    saveQrEntry(url: string, notes: string, compositeImage: string | null): Promise<QrEntry>;
    saveStylePreset(name: string, dotColor: string, bgColor: string, logoData: string | null): Promise<StylePreset>;
    signUpForEmail(firstName: string, email: string): Promise<boolean>;
    unlockAnalytics(blockHeight: bigint): Promise<{
        __kind__: "ok";
        ok: null;
    } | {
        __kind__: "err";
        err: string;
    }>;
    updateDripTemplate(id: bigint, subject: string, htmlBody: string): Promise<boolean>;
    updateTickerMessage(id: string, message: string): Promise<{
        __kind__: "ok";
        ok: null;
    } | {
        __kind__: "err";
        err: string;
    }>;
}
