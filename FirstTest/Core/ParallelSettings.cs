using NUnit.Framework;

// Chay song song o cap do Fixture (cac class test chay dong thoi).
[assembly: Parallelizable(ParallelScope.Fixtures)]

// Chon N = 4 vi may co 4 nhan CPU logic (Environment.ProcessorCount = 4, toi da 4).
// Attribute yeu cau hang so bien dich; muon doi so luong, sua gia tri trong ngoac.
[assembly: LevelOfParallelism(4)]
