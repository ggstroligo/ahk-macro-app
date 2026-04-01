using System;
using System.Drawing;
using System.Drawing.Imaging;
using System.IO;
using System.Collections.Generic;
using System.Text;
using System.Runtime.InteropServices;
using System.Threading;
using System.Windows.Forms;

namespace VisionHelper
{
    class Program
    {
        static string logPath = "vision_debug.log";
        static StringBuilder log = new StringBuilder();

        // WM_COPYDATA IPC
        const int WM_COPYDATA = 0x004A;

        [StructLayout(LayoutKind.Sequential)]
        struct COPYDATASTRUCT {
            public IntPtr dwData;
            public int    cbData;
            public IntPtr lpData;
        }

        [DllImport("user32.dll", CharSet = CharSet.Auto)]
        static extern IntPtr SendMessage(IntPtr hWnd, int Msg, IntPtr wParam, ref COPYDATASTRUCT lParam);

        static void Main(string[] args)
        {
            if (args.Length == 0) return;
            string command = args[0].ToLower();

            try {
                if (command == "--scan") {
                    int monIdx = args.Length > 1 ? int.Parse(args[1]) : 0;
                    string outPath = args.Length > 2 ? args[2] : "scan.bmp";
                    DoScan(monIdx, outPath);
                }
                else if (command == "--find-template") {
                    string scanPath = args[1];
                    string templatePath = args[2];
                    DoFindTemplate(scanPath, templatePath);
                }
                else if (command == "--read-at") {
                    // --read-at <hpX> <hpY> <spX> <spY> <boxW> <boxH>
                    int hpX = int.Parse(args[1]), hpY = int.Parse(args[2]);
                    int spX = int.Parse(args[3]), spY = int.Parse(args[4]);
                    int boxW = int.Parse(args[5]), boxH = int.Parse(args[6]);

                    int hp = ReadOCR(hpX, hpY, boxW, boxH, "HP");
                    int sp = ReadOCR(spX, spY, boxW, boxH, "SP");

                    Console.WriteLine("{\"hp_ocr\": " + hp + ", \"sp_ocr\": " + sp + "}");
                }
                else if (command == "--daemon-ipc") {
                    // --daemon-ipc <targetHwnd> <hpX> <hpY> <spX> <spY> <boxW> <boxH> [intervalMs]
                    // Runs in loop, sends "hp=NN;sp=NN" via WM_COPYDATA to targetHwnd
                    IntPtr targetHwnd = new IntPtr(long.Parse(args[1]));
                    int hpX = int.Parse(args[2]), hpY = int.Parse(args[3]);
                    int spX = int.Parse(args[4]), spY = int.Parse(args[5]);
                    int boxW = int.Parse(args[6]), boxH = int.Parse(args[7]);
                    int interval = args.Length > 8 ? int.Parse(args[8]) : 150;

                    RunDaemon(targetHwnd, hpX, hpY, spX, spY, boxW, boxH, interval);
                }
                else if (command == "--read-stats") {
                    // Retrocompatibilidade
                    int hX = int.Parse(args[1]), hY = int.Parse(args[2]);
                    int sX = int.Parse(args[4]), sY = int.Parse(args[5]);
                    int off = int.Parse(args[7]);

                    int hp = ReadOCR(hX + off - 5, hY - 8, 35, 16, "HP");
                    int sp = ReadOCR(sX + off - 5, sY - 8, 35, 16, "SP");

                    Console.WriteLine("{\"hp_ocr\": " + hp + ", \"sp_ocr\": " + sp + ", \"hp_bar\": 100, \"sp_bar\": 100}");
                }
            } catch (Exception ex) {
                Console.WriteLine("{\"error\": \"" + ex.Message.Replace("\"", "'").Replace("\n"," ") + "\"}");
            }
        }

        // =====================================================================
        // DAEMON MODE: Loop continuo com IPC via WM_COPYDATA
        // =====================================================================
        static void RunDaemon(IntPtr targetHwnd, int hpX, int hpY, int spX, int spY, int boxW, int boxH, int intervalMs)
        {
            while (true) {
                try {
                    int hp = ReadOCR(hpX, hpY, boxW, boxH, "HP");
                    int sp = ReadOCR(spX, spY, boxW, boxH, "SP");
                    string msg = "hp=" + hp + ";sp=" + sp;
                    SendCopyData(targetHwnd, msg);
                } catch {
                    // Silencioso — continua tentando
                }
                Thread.Sleep(intervalMs);
            }
        }

        static void SendCopyData(IntPtr targetHwnd, string message)
        {
            byte[] bytes = Encoding.UTF8.GetBytes(message + "\0");
            IntPtr pData = Marshal.AllocHGlobal(bytes.Length);
            try {
                Marshal.Copy(bytes, 0, pData, bytes.Length);
                COPYDATASTRUCT cds;
                cds.dwData = new IntPtr(0x4D54);  // "MT" magic identifier
                cds.cbData = bytes.Length;
                cds.lpData = pData;
                SendMessage(targetHwnd, WM_COPYDATA, IntPtr.Zero, ref cds);
            } finally {
                Marshal.FreeHGlobal(pData);
            }
        }

        // =====================================================================
        // COMANDO: --scan  (Screenshot do monitor)
        // =====================================================================
        static void DoScan(int monitorIndex, string outputPath)
        {
            Screen[] screens = Screen.AllScreens;
            if (monitorIndex < 0 || monitorIndex >= screens.Length)
                monitorIndex = 0;
            Screen scr = screens[monitorIndex];
            Rectangle bounds = scr.Bounds;
            using (Bitmap bmp = new Bitmap(bounds.Width, bounds.Height)) {
                using (Graphics g = Graphics.FromImage(bmp))
                    g.CopyFromScreen(bounds.X, bounds.Y, 0, 0, bounds.Size);
                string dir = Path.GetDirectoryName(outputPath);
                if (!string.IsNullOrEmpty(dir) && !Directory.Exists(dir))
                    Directory.CreateDirectory(dir);
                bmp.Save(outputPath, ImageFormat.Bmp);
            }
        }

        // =====================================================================
        // COMANDO: --find-template  (Busca template no scan)
        // =====================================================================
        static void DoFindTemplate(string scanPath, string templatePath)
        {
            if (!File.Exists(scanPath) || !File.Exists(templatePath)) {
                Console.WriteLine("{\"status\": \"fail\", \"reason\": \"file_not_found\"}");
                return;
            }
            using (Bitmap scan = new Bitmap(scanPath))
            using (Bitmap tmpl = new Bitmap(templatePath))
            {
                int tw = tmpl.Width, th = tmpl.Height;
                int sw = scan.Width, sh = scan.Height;
                if (tw > sw || th > sh) {
                    Console.WriteLine("{\"status\": \"fail\", \"reason\": \"template_larger_than_scan\"}");
                    return;
                }
                Color[,] tmplPix = new Color[tw, th];
                for (int y = 0; y < th; y++)
                    for (int x = 0; x < tw; x++)
                        tmplPix[x, y] = tmpl.GetPixel(x, y);

                int bestX = -1, bestY = -1;
                double bestScore = 0;
                int tolerance = 30;

                for (int sy = 0; sy <= sh - th; sy++) {
                    for (int sx = 0; sx <= sw - tw; sx++) {
                        int matched = 0;
                        int total = tw * th;
                        bool earlyExit = false;
                        for (int ty = 0; ty < th && !earlyExit; ty++) {
                            for (int tx = 0; tx < tw && !earlyExit; tx++) {
                                Color sc = scan.GetPixel(sx + tx, sy + ty);
                                Color tc = tmplPix[tx, ty];
                                if (Math.Abs(sc.R - tc.R) <= tolerance &&
                                    Math.Abs(sc.G - tc.G) <= tolerance &&
                                    Math.Abs(sc.B - tc.B) <= tolerance) {
                                    matched++;
                                } else {
                                    int remaining = total - (ty * tw + tx);
                                    if ((matched + remaining) < total * 0.85)
                                        earlyExit = true;
                                }
                            }
                        }
                        double score = (double)matched / total;
                        if (score > bestScore) { bestScore = score; bestX = sx; bestY = sy; }
                        if (score >= 0.95) {
                            Console.WriteLine("{\"status\": \"success\", \"x\": " + sx + ", \"y\": " + sy + ", \"score\": " + score.ToString("F3").Replace(",",".") + "}");
                            return;
                        }
                    }
                }
                if (bestScore >= 0.80)
                    Console.WriteLine("{\"status\": \"success\", \"x\": " + bestX + ", \"y\": " + bestY + ", \"score\": " + bestScore.ToString("F3").Replace(",",".") + "}");
                else
                    Console.WriteLine("{\"status\": \"fail\", \"best_score\": " + bestScore.ToString("F3").Replace(",",".") + ", \"best_x\": " + bestX + ", \"best_y\": " + bestY + "}");
            }
        }

        // =====================================================================
        // Motor OCR v30 (Colunas Escuras / Contraste)
        // =====================================================================
        static int ReadOCR(int x, int y, int w, int h, string label)
        {
            try {
                using (Bitmap bmp = new Bitmap(w, h)) {
                    using (Graphics g = Graphics.FromImage(bmp)) g.CopyFromScreen(x, y, 0, 0, new Size(w, h));
                    bool[,] bits = new bool[w, h];
                    int totalDark = 0;
                    for(int j=0; j<h; j++) for(int i=0; i<w; i++) {
                        Color p = bmp.GetPixel(i, j);
                        bits[i, j] = (p.R + p.G + p.B < 250); 
                        if (bits[i, j]) totalDark++;
                    }
                    if (totalDark > (w * h * 0.8) || totalDark < 2) return -1;

                    List<int> strokes = new List<int>();
                    for (int i = 0; i < w; i++) {
                        int c = 0;
                        for (int j = 0; j < h; j++) if (bits[i, j]) c++;
                        if (c >= 2) strokes.Add(i);
                    }
                    string res = "";
                    if (strokes.Count == 0) return -1;
                    int start = strokes[0], last = strokes[0];
                    for (int k = 1; k < strokes.Count; k++) {
                        if (strokes[k] - last > 1) { 
                            res += Identify(start, last, label);
                            start = strokes[k];
                        }
                        last = strokes[k];
                    }
                    res += Identify(start, last, label);
                    res = res.Replace("%", "");
                    if (res.Length > 3) res = res.Substring(0, 3);
                    return res.Length > 0 ? int.Parse(res) : -1;
                }
            } catch { return -1; }
        }

        static string Identify(int start, int end, string label) {
            int width = end - start + 1;
            if (width <= 2) return "1";
            if (width >= 3 && width <= 6) return "0";
            if (width >= 7) return "%";
            return "";
        }
    }
}
