using System;
using System.IO;
using UnityEngine;

namespace LittleWorld.Save
{
    [Serializable]
    internal sealed class CitySaveData
    {
        public int schemaVersion = 1;
        public bool hasPlayerPosition;
        public float playerX;
        public float playerY;
        public float playerZ;
    }

    public sealed class LocalCitySave
    {
        private const int CurrentSchemaVersion = 1;
        private readonly string savePath;
        private CitySaveData data;

        public LocalCitySave()
        {
            savePath = Path.Combine(Application.persistentDataPath, "little_world_city_save.json");
            data = LoadFromDisk();
        }

        public bool TryGetPlayerPosition(out Vector3 position)
        {
            position = Vector3.zero;
            if (data == null || !data.hasPlayerPosition)
            {
                return false;
            }

            Vector3 candidate = new Vector3(data.playerX, data.playerY, data.playerZ);
            if (!IsValidPosition(candidate))
            {
                data.hasPlayerPosition = false;
                return false;
            }

            position = candidate;
            return true;
        }

        public void SavePlayerPosition(Vector3 position)
        {
            if (!IsValidPosition(position))
            {
                Debug.LogWarning("Little World skipped an invalid player save position.");
                return;
            }

            data.playerX = position.x;
            data.playerY = position.y;
            data.playerZ = position.z;
            data.hasPlayerPosition = true;
            SaveToDisk();
        }

        private CitySaveData LoadFromDisk()
        {
            if (!File.Exists(savePath))
            {
                return new CitySaveData();
            }

            try
            {
                string json = File.ReadAllText(savePath);
                CitySaveData loaded = JsonUtility.FromJson<CitySaveData>(json);
                if (loaded == null || loaded.schemaVersion != CurrentSchemaVersion)
                {
                    Debug.LogWarning("Little World save schema is unsupported; starting a new city position save.");
                    return new CitySaveData();
                }

                if (loaded.hasPlayerPosition &&
                    !IsValidPosition(new Vector3(loaded.playerX, loaded.playerY, loaded.playerZ)))
                {
                    Debug.LogWarning("Little World found an invalid saved position and will use the map spawn.");
                    loaded.hasPlayerPosition = false;
                }

                return loaded;
            }
            catch (Exception exception)
            {
                Debug.LogWarning("Little World could not read the local save: " + exception.Message);
                return new CitySaveData();
            }
        }

        private void SaveToDisk()
        {
            string temporaryPath = savePath + ".tmp";
            try
            {
                string directory = Path.GetDirectoryName(savePath);
                if (string.IsNullOrEmpty(directory))
                {
                    throw new IOException("Save directory is unavailable.");
                }

                Directory.CreateDirectory(directory);
                File.WriteAllText(temporaryPath, JsonUtility.ToJson(data, true));

                if (File.Exists(savePath))
                {
                    File.Replace(temporaryPath, savePath, null);
                }
                else
                {
                    File.Move(temporaryPath, savePath);
                }
            }
            catch (Exception exception)
            {
                Debug.LogWarning("Little World could not save city progress: " + exception.Message);
                TryDeleteTemporaryFile(temporaryPath);
            }
        }

        private static void TryDeleteTemporaryFile(string path)
        {
            try
            {
                if (File.Exists(path))
                {
                    File.Delete(path);
                }
            }
            catch (IOException)
            {
                // A later save may clean up the temporary file.
            }
            catch (UnauthorizedAccessException)
            {
                // The main save remains untouched when cleanup is not permitted.
            }
        }

        private static bool IsValidPosition(Vector3 position)
        {
            return IsFinite(position.x) && IsFinite(position.y) && IsFinite(position.z) &&
                   Mathf.Abs(position.x) <= 4000f &&
                   position.y >= -20f && position.y <= 500f &&
                   Mathf.Abs(position.z) <= 4000f;
        }

        private static bool IsFinite(float value)
        {
            return !float.IsNaN(value) && !float.IsInfinity(value);
        }
    }
}
