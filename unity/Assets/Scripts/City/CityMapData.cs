using System;
using UnityEngine;

namespace LittleWorld.City
{
    [Serializable]
    public sealed class CityMapData
    {
        public int schema;
        public string source;
        public string license;
        public string attribution;
        public string generated_utc;
        public float chunk_size;
        public CityMapStats stats;
        public CityPointOfInterest[] pois;
        public CityChunkData[] chunks;
    }

    [Serializable]
    public sealed class CityMapStats
    {
        public int chunks;
        public int road_segments;
        public int buildings;
        public int points_of_interest;
    }

    [Serializable]
    public sealed class CityChunkData
    {
        public string key;
        public int x;
        public int z;
        public CityRoadData[] roads;
        public CityBuildingData[] buildings;
    }

    [Serializable]
    public sealed class CityRoadData
    {
        public string id;
        public string roadClass;
        public string name;
        public float width;
        public CityPoint[] points;
    }

    [Serializable]
    public sealed class CityBuildingData
    {
        public string id;
        public string name;
        public string kind;
        public float height;
        public int levels;
        public float area;
        public CityPoint[] points;
    }

    [Serializable]
    public sealed class CityPointOfInterest
    {
        public string id;
        public string name;
        public string category;
        public float x;
        public float z;
    }

    [Serializable]
    public struct CityPoint
    {
        public float x;
        public float z;
    }
}
