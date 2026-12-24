package main

import (
	"context"
	"errors"
	"log/slog"
	"net/http"
	"os"
	"os/signal"
	"syscall"
	"time"

	"kubik.kg/backend/config"
	deliveryHttp "kubik.kg/backend/internal/delivery/http"
	"kubik.kg/backend/internal/delivery/ws"
	"kubik.kg/backend/internal/repository/postgres"
	"kubik.kg/backend/internal/service"
)

func main() {
	cfg := config.Load()

	// 1. Structured Logging with log/slog
	var logLevel slog.Level // info по умолчанию
	_ = logLevel.UnmarshalText([]byte(cfg.LogLevel))
	logger := slog.New(slog.NewJSONHandler(os.Stdout, &slog.HandlerOptions{
		Level: logLevel,
	}))
	slog.SetDefault(logger)

	slog.Info("starting JolCargo (CargoPool KG) backend service",
		"service", "jolkargo-api",
		"city", "Bishkek",
		"version", "1.0.0",
	)

	// 3. Connect to PostgreSQL (pgxpool)
	ctx, cancel := context.WithTimeout(context.Background(), 10*time.Second)
	defer cancel()

	db, err := postgres.NewDB(ctx, cfg.DatabaseURL)
	if err != nil {
		slog.Error("fatal: failed to initialize database pool", "error", err)
		os.Exit(1)
	}
	defer db.Close()

	// 4. Initialize Repositories
	tripRepo := postgres.NewTripRepository(db.Pool)
	slotRepo := postgres.NewSlotRepository(db.Pool)
	bookingRepo := postgres.NewBookingRepository(db.Pool)
	hubRepo := postgres.NewHubRepository(db.Pool)
	slotBookingRepo := postgres.NewSlotBookingRepository(db.Pool)

	// 5. Initialize Realtime WebSocket Hub
	wsHub := ws.NewHub()
	go wsHub.Run()
	slog.Info("websocket hub started")

	// 6. Initialize Business Services
	tripService := service.NewTripService(tripRepo, slotRepo, hubRepo)
	bookingService := service.NewBookingService(bookingRepo, wsHub)
	slotBookingService := service.NewSlotBookingService(db.Pool, slotBookingRepo, wsHub)
	batchingEngine := service.NewBatchingEngineService(cfg.TwoGISKey)
	matchService := service.NewMatchService(slotBookingRepo, batchingEngine)

	// 7. Initialize HTTP Handlers & Router
	tripHandler := deliveryHttp.NewTripHandler(tripService)
	bookingHandler := deliveryHttp.NewBookingHandler(bookingService, slotBookingService)
	driverHandler := deliveryHttp.NewDriverHandler(bookingService, tripService)
	jolCargoHandler := deliveryHttp.NewJolCargoHandler(slotBookingService, slotBookingRepo, wsHub)

	router := deliveryHttp.NewRouter(deliveryHttp.RouterConfig{
		TripHandler:     tripHandler,
		BookingHandler:  bookingHandler,
		DriverHandler:   driverHandler,
		JolCargoHandler: jolCargoHandler,
		MatchHandler:    deliveryHttp.NewMatchHandler(matchService),
		WSHub:           wsHub,
		AllowedOrigins:  cfg.CORSOrigins,
	})

	// 8. Start HTTP Server with Graceful Shutdown
	srv := &http.Server{
		Addr:         ":" + cfg.Port,
		Handler:      router,
		ReadTimeout:  15 * time.Second,
		WriteTimeout: 15 * time.Second,
		IdleTimeout:  60 * time.Second,
	}

	go func() {
		slog.Info("http server listening", "port", cfg.Port)
		if err := srv.ListenAndServe(); err != nil && !errors.Is(err, http.ErrServerClosed) {
			slog.Error("http server failed", "error", err)
			os.Exit(1)
		}
	}()

	// 9. Graceful Shutdown on SIGINT / SIGTERM
	quit := make(chan os.Signal, 1)
	signal.Notify(quit, os.Interrupt, syscall.SIGTERM)
	sig := <-quit
	slog.Info("received shutdown signal, terminating gracefully...", "signal", sig.String())

	shutdownCtx, shutdownCancel := context.WithTimeout(context.Background(), 10*time.Second)
	defer shutdownCancel()

	if err := srv.Shutdown(shutdownCtx); err != nil {
		slog.Error("server forced to shutdown", "error", err)
	}

	slog.Info("JolCargo backend server exited gracefully")
}
