using NUnit.Framework;

namespace FirstTests.Utilities;

public static class Log
{
    public static void Info(string message) => Write("INFO", message);

    public static void Warn(string message) => Write("WARN", message);

    public static void Error(string message) => Write("ERROR", message);

    private static void Write(string level, string message)
    {
        string timestamp = DateTime.Now.ToString("yyyy-MM-dd HH:mm:ss.fff");
        int threadId = Environment.CurrentManagedThreadId;
        TestContext.Progress.WriteLine($"{timestamp} [{level}] [T{threadId:00}] {message}");
    }
}
