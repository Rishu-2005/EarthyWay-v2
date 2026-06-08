package com.earthyway.service;

import com.earthyway.dao.GeocodeCacheDao;
import java.io.BufferedReader;
import java.io.InputStreamReader;
import java.net.HttpURLConnection;
import java.net.URL;
import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;

public class GeocodeService {
    private final GeocodeCacheDao cacheDao = new GeocodeCacheDao();

    public double[] geocode(String placeName) {
        if (placeName == null || placeName.trim().isEmpty()) {
            return new double[]{0.0, 0.0};
        }
        
        // 1. Check MySQL Cache First
        double[] cached = cacheDao.getCachedCoords(placeName);
        if (cached != null) {
            return cached;
        }

        // 2. Perform keyless Photon API lookup
        try {
            String query = URLEncoder.encode(placeName.trim(), StandardCharsets.UTF_8.toString());
            URL url = new URL("https://photon.komoot.io/api/?q=" + query + "&limit=1");
            HttpURLConnection conn = (HttpURLConnection) url.openConnection();
            conn.setRequestMethod("GET");
            conn.setRequestProperty("User-Agent", "EarthyWay Ride Share app");
            conn.setConnectTimeout(4000);
            conn.setReadTimeout(4000);

            if (conn.getResponseCode() == 200) {
                BufferedReader in = new BufferedReader(new InputStreamReader(conn.getInputStream()));
                StringBuilder response = new StringBuilder();
                String line;
                while ((line = in.readLine()) != null) {
                    response.append(line);
                }
                in.close();

                String json = response.toString();
                int coordsIdx = json.indexOf("\"coordinates\"");
                if (coordsIdx != -1) {
                    int startBracket = json.indexOf("[", coordsIdx);
                    int endBracket = json.indexOf("]", startBracket);
                    if (startBracket != -1 && endBracket != -1) {
                        String coordsStr = json.substring(startBracket + 1, endBracket);
                        String[] parts = coordsStr.split(",");
                        if (parts.length >= 2) {
                            double lon = Double.parseDouble(parts[0].trim());
                            double lat = Double.parseDouble(parts[1].trim());
                            // Store in cache
                            cacheDao.cacheCoords(placeName, lat, lon);
                            return new double[]{lat, lon};
                        }
                    }
                }
            }
        } catch (Exception e) {
            System.err.println("Photon geocoding failed, using local seed coordinates fallback.");
        }

        // 3. Static Offline/Seed Coordinate Fallbacks
        double[] fallback = getFallbackCoords(placeName);
        if (fallback != null) {
            cacheDao.cacheCoords(placeName, fallback[0], fallback[1]);
            return fallback;
        }
        return new double[]{0.0, 0.0};
    }

    private double[] getFallbackCoords(String placeName) {
        String lower = placeName.toLowerCase();
        if (lower.contains("delhi")) return new double[]{28.6139, 77.2090};
        if (lower.contains("jaipur")) return new double[]{26.9124, 75.7873};
        if (lower.contains("mumbai")) return new double[]{19.0760, 72.8777};
        if (lower.contains("pune")) return new double[]{18.5204, 73.8567};
        if (lower.contains("bangalore")) return new double[]{12.9716, 77.5946};
        if (lower.contains("chennai")) return new double[]{13.0827, 80.2707};
        if (lower.contains("kolkata")) return new double[]{22.5726, 88.3639};
        if (lower.contains("hyderabad")) return new double[]{17.3850, 78.4867};
        return null;
    }
}
