using System;
using UnityEngine;

namespace LittleWorld.City
{
    public static class CityMapLoader
    {
        private const string ResourceName = "sandakan_city";
        private const int ExpectedSchema = 1;
        private const float ExpectedChunkSize = 256f;
        private const int MaximumChunks = 5000;
        private const int MaximumRoadsPerChunk = 10000;
        private const int MaximumBuildingsPerChunk = 5000;
        private const int MaximumBuildingPoints = 512;

        public static bool TryLoad(out CityMapData map, out string error)
        {
            map = null;
            error = string.Empty;

            TextAsset asset = Resources.Load<TextAsset>(ResourceName);
            if (asset == null)
            {
                error = "Sandakan map data is missing. Run the map preparation commands in docs/UNITY_MIGRATION.md.";
                return false;
            }

            try
            {
                CityMapData candidate = JsonUtility.FromJson<CityMapData>(asset.text);
                if (!Validate(candidate, out error))
                {
                    return false;
                }

                map = candidate;
                return true;
            }
            catch (Exception exception)
            {
                error = "Sandakan map JSON could not be parsed: " + exception.Message;
                return false;
            }
        }

        private static bool Validate(CityMapData map, out string error)
        {
            error = string.Empty;
            if (map == null || map.schema != ExpectedSchema)
            {
                error = "Unsupported or empty Sandakan map schema.";
                return false;
            }

            if (!string.Equals(map.source, "OpenStreetMap", StringComparison.Ordinal) ||
                !string.Equals(map.license, "ODbL-1.0", StringComparison.Ordinal) ||
                !string.Equals(map.attribution, "© OpenStreetMap contributors", StringComparison.Ordinal))
            {
                error = "Map source, licence or required OpenStreetMap attribution is invalid.";
                return false;
            }

            if (!IsFinite(map.chunk_size) || !Mathf.Approximately(map.chunk_size, ExpectedChunkSize))
            {
                error = "Map chunk size must be exactly 256 metres.";
                return false;
            }

            if (map.chunks == null || map.chunks.Length == 0 || map.chunks.Length > MaximumChunks)
            {
                error = "Map chunk count is empty or exceeds the safety limit.";
                return false;
            }

            for (int chunkIndex = 0; chunkIndex < map.chunks.Length; chunkIndex++)
            {
                CityChunkData chunk = map.chunks[chunkIndex];
                if (chunk == null || string.IsNullOrWhiteSpace(chunk.key))
                {
                    error = "Map contains an invalid chunk at index " + chunkIndex + ".";
                    return false;
                }

                string expectedKey = chunk.x.ToString() + "_" + chunk.z.ToString();
                if (!string.Equals(chunk.key, expectedKey, StringComparison.Ordinal))
                {
                    error = "Map chunk key does not match its coordinates: " + chunk.key;
                    return false;
                }

                if ((chunk.roads != null && chunk.roads.Length > MaximumRoadsPerChunk) ||
                    (chunk.buildings != null && chunk.buildings.Length > MaximumBuildingsPerChunk))
                {
                    error = "Map chunk exceeds its geometry safety limit: " + chunk.key;
                    return false;
                }

                if (!ValidateRoads(chunk.roads, chunk.key, out error) ||
                    !ValidateBuildings(chunk.buildings, chunk.key, out error))
                {
                    return false;
                }
            }

            return true;
        }

        private static bool ValidateRoads(CityRoadData[] roads, string chunkKey, out string error)
        {
            error = string.Empty;
            if (roads == null)
            {
                return true;
            }

            for (int index = 0; index < roads.Length; index++)
            {
                CityRoadData road = roads[index];
                if (road == null || road.points == null || road.points.Length != 2 ||
                    !IsFinite(road.width) || road.width < 1.5f || road.width > 20f ||
                    !IsFinite(road.points[0].x) || !IsFinite(road.points[0].z) ||
                    !IsFinite(road.points[1].x) || !IsFinite(road.points[1].z))
                {
                    error = "Invalid road geometry in chunk " + chunkKey + " at index " + index + ".";
                    return false;
                }
            }

            return true;
        }

        private static bool ValidateBuildings(CityBuildingData[] buildings, string chunkKey, out string error)
        {
            error = string.Empty;
            if (buildings == null)
            {
                return true;
            }

            for (int index = 0; index < buildings.Length; index++)
            {
                CityBuildingData building = buildings[index];
                if (building == null || building.points == null ||
                    building.points.Length < 3 || building.points.Length > MaximumBuildingPoints ||
                    !IsFinite(building.height) || building.height < 3f || building.height > 180f)
                {
                    error = "Invalid building geometry in chunk " + chunkKey + " at index " + index + ".";
                    return false;
                }

                for (int pointIndex = 0; pointIndex < building.points.Length; pointIndex++)
                {
                    CityPoint point = building.points[pointIndex];
                    if (!IsFinite(point.x) || !IsFinite(point.z))
                    {
                        error = "Non-finite building point in chunk " + chunkKey + ".";
                        return false;
                    }
                }
            }

            return true;
        }

        private static bool IsFinite(float value)
        {
            return !float.IsNaN(value) && !float.IsInfinity(value);
        }
    }
}
