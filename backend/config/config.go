package config

import (
	"os"
)

type Config struct {
	Port        string
	DatabaseURL string
	AppEnv      string
	LogLevel    string
	CORSOrigins string
	TwoGISKey   string
}

func Load() *Config {
	port := getEnv("PORT", "8080")
	dbURL := getEnv("DATABASE_URL", "postgres://jolkargo:jolkargo_pass@localhost:5433/jolkargo_db?sslmode=disable")
	appEnv := getEnv("APP_ENV", "development")
	logLevel := getEnv("LOG_LEVEL", "info")

	return &Config{
		Port:        port,
		DatabaseURL: dbURL,
		AppEnv:      appEnv,
		LogLevel:    logLevel,
		CORSOrigins: getEnv("CORS_ALLOWED_ORIGINS", "*"),
		TwoGISKey:   os.Getenv("TWOGIS_API_KEY"),
	}
}

func getEnv(key, defaultVal string) string {
	if val := os.Getenv(key); val != "" {
		return val
	}
	return defaultVal
}
