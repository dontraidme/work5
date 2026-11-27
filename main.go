package main

import (
	"fmt"
	"os"
	"strings"
)

const Version = "1.0.0"

func at(s []string, i int) string {
	if i >= 0 && i < len(s) {
		return s[i]
	}
	return ""
}

func main() {
	if at(os.Args, 1) == "--version" || at(os.Args, 1) == "-v" {
		fmt.Printf("syspulse version %s\n", Version)
		return
	}

	fmt.Printf("=== Syspulse v%s ===\n", Version)

	if up, err := os.ReadFile("/proc/uptime"); err == nil {
		fields := strings.Fields(string(up))
		if len(fields) > 0 {
			fmt.Printf("Uptime: %s sec\n", at(fields, 0))
		}
	}

	if load, err := os.ReadFile("/proc/loadavg"); err == nil {
		fields := strings.Fields(string(load))
		if len(fields) >= 3 {
			fmt.Printf("Load Average: %s, %s, %s\n", at(fields, 0), at(fields, 1), at(fields, 2))
		}
	}

	if mem, err := os.ReadFile("/proc/meminfo"); err == nil {
		lines := strings.Split(string(mem), "\n")
		for _, line := range lines {
			if strings.HasPrefix(line, "MemTotal:") || strings.HasPrefix(line, "MemAvailable:") {
				fmt.Println(line)
			}
		}
	}
}
