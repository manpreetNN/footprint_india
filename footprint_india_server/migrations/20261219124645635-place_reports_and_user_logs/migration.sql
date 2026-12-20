BEGIN;

--
-- ACTION CREATE TABLE
--
CREATE TABLE "place_report" (
    "id" bigserial PRIMARY KEY,
    "placeQuery" text NOT NULL,
    "normalizedName" text NOT NULL,
    "stateOrRegion" text NOT NULL,
    "language" text NOT NULL,
    "photosJson" text NOT NULL,
    "quickFactsJson" text NOT NULL,
    "storyChaptersJson" text NOT NULL,
    "readingTimeMinutes" bigint NOT NULL,
    "timelineJson" text NOT NULL,
    "hiddenGemsJson" text NOT NULL,
    "nearbyPlacesJson" text NOT NULL,
    "audioBase64" text,
    "audioMimeType" text,
    "audioVoiceName" text,
    "createdAt" timestamp without time zone NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- Indexes
CREATE UNIQUE INDEX "place_language_unique" ON "place_report" USING btree ("placeQuery", "language");

--
-- ACTION CREATE TABLE
--
CREATE TABLE "user_log" (
    "id" bigserial PRIMARY KEY,
    "ownerId" text NOT NULL,
    "placeReportId" bigint NOT NULL,
    "placeName" text NOT NULL,
    "stateOrRegion" text NOT NULL,
    "language" text NOT NULL,
    "coverPhotoUrl" text,
    "isBookmarked" boolean NOT NULL DEFAULT false,
    "personalNote" text,
    "viewedAt" timestamp without time zone NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- Indexes
CREATE INDEX "owner_viewed" ON "user_log" USING btree ("ownerId", "viewedAt");
CREATE UNIQUE INDEX "owner_report_unique" ON "user_log" USING btree ("ownerId", "placeReportId");

--
-- ACTION CREATE FOREIGN KEY
--
ALTER TABLE ONLY "user_log"
    ADD CONSTRAINT "user_log_fk_0"
    FOREIGN KEY("placeReportId")
    REFERENCES "place_report"("id")
    ON DELETE NO ACTION
    ON UPDATE NO ACTION;


--
-- MIGRATION VERSION FOR footprint_india
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('footprint_india', '20261219124645635-place_reports_and_user_logs', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261219124645635-place_reports_and_user_logs', "timestamp" = now();

--
-- MIGRATION VERSION FOR serverpod
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('serverpod', '20261016112037532', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261016112037532', "timestamp" = now();

--
-- MIGRATION VERSION FOR serverpod_auth_idp
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('serverpod_auth_idp', '20261125164232178', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261125164232178', "timestamp" = now();

--
-- MIGRATION VERSION FOR serverpod_auth_core
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('serverpod_auth_core', '20261016112140362', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261016112140362', "timestamp" = now();


COMMIT;
