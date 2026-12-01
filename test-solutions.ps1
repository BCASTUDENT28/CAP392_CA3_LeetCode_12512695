param([ValidateRange(0,16)][int]$Problem = 0)

$ErrorActionPreference = 'Stop'
$testCases = @{
1 = @'
assert java.util.Arrays.equals(s.runningSum(new int[]{1,2,3,4}), new int[]{1,3,6,10});
assert java.util.Arrays.equals(s.runningSum(new int[]{-2,2,-1}), new int[]{-2,0,-1});
'@
2 = @'
assert s.maximumWealth(new int[][]{{1,2,3},{3,2,1}}) == 6;
assert s.maximumWealth(new int[][]{{1},{10}}) == 10;
'@
3 = @'
assert s.findNumbers(new int[]{12,345,2,6,7896}) == 2;
assert s.findNumbers(new int[]{9,10,99,100,99999,100000}) == 3;
'@
4 = @'
assert java.util.Arrays.equals(s.getConcatenation(new int[]{1,2,1}), new int[]{1,2,1,1,2,1});
assert java.util.Arrays.equals(s.getConcatenation(new int[]{7}), new int[]{7,7});
'@
5 = @'
ParkingSystem parking = new ParkingSystem(1,1,0);
assert parking.addCar(1);
assert parking.addCar(2);
assert !parking.addCar(3);
assert !parking.addCar(1);
'@
6 = @'
assert s.fib(4) == 3;
assert s.fib(0) == 0;
assert s.fib(1) == 1;
assert s.fib(30) == 832040;
'@
7 = @'
assert s.addDigits(38) == 2;
assert s.addDigits(0) == 0;
assert s.addDigits(Integer.MAX_VALUE) == 1;
'@
8 = @'
assert s.isPowerOfTwo(1);
assert s.isPowerOfTwo(1 << 30);
assert !s.isPowerOfTwo(3);
assert !s.isPowerOfTwo(0);
assert !s.isPowerOfTwo(Integer.MIN_VALUE);
'@
9 = @'
assert s.subtractProductAndSum(234) == 15;
assert s.subtractProductAndSum(101) == -2;
assert s.subtractProductAndSum(9) == 0;
'@
10 = @'
int[] colors = {2,0,2,1,1,0};
s.sortColors(colors);
assert java.util.Arrays.equals(colors, new int[]{0,0,1,1,2,2});
int[] single = {2};
s.sortColors(single);
assert single[0] == 2;
'@
11 = @'
assert s.reverseWords("the sky is blue").equals("blue is sky the");
assert s.reverseWords("  hello   world  ").equals("world hello");
assert s.reverseWords("word").equals("word");
'@
12 = @'
assert s.reverse(123) == 321;
assert s.reverse(-120) == -21;
assert s.reverse(0) == 0;
assert s.reverse(1463847412) == 2147483641;
assert s.reverse(-1463847412) == -2147483641;
assert s.reverse(1563847412) == 0;
assert s.reverse(-1563847412) == 0;
assert s.reverse(Integer.MIN_VALUE) == 0;
java.util.Random random = new java.util.Random(7);
for (int i = 0; i < 10000; i++) {
    int value = random.nextInt();
    long magnitude = Long.parseLong(new StringBuilder(Long.toString(Math.abs((long) value))).reverse().toString());
    long expected = value < 0 ? -magnitude : magnitude;
    assert s.reverse(value) == (expected < Integer.MIN_VALUE || expected > Integer.MAX_VALUE ? 0 : (int) expected) : value;
}
'@
13 = @'
assert Math.abs(s.myPow(2.1,3) - 9.261) < 1e-9;
assert s.myPow(2,-2) == 0.25;
assert s.myPow(2,0) == 1;
assert s.myPow(-1,Integer.MIN_VALUE) == 1;
assert s.myPow(-2,3) == -8;
'@
14 = @'
assert java.util.Set.of("bab", "aba").contains(s.longestPalindrome("babad"));
assert s.longestPalindrome("cbbd").equals("bb");
assert s.longestPalindrome("a").equals("a");
assert s.longestPalindrome("aaaa").equals("aaaa");
'@
15 = @'
assert s.trap(new int[]{0,1,0,2,1,0,1,3,2,1,2,1}) == 6;
assert s.trap(new int[]{4,2,0,3,2,5}) == 9;
assert s.trap(new int[]{1,2,3}) == 0;
assert s.trap(new int[]{5,0,5}) == 5;
'@
16 = @'
assert s.numberToWords(123).equals("One Hundred Twenty Three");
assert s.numberToWords(0).equals("Zero");
assert s.numberToWords(1000010).equals("One Million Ten");
assert s.numberToWords(Integer.MAX_VALUE).equals("Two Billion One Hundred Forty Seven Million Four Hundred Eighty Three Thousand Six Hundred Forty Seven");
'@
}

$solutions = @(Get-ChildItem -LiteralPath @("$PSScriptRoot/Easy", "$PSScriptRoot/Medium", "$PSScriptRoot/Hard") -Filter '*.java' |
    Sort-Object Name)
if ($Problem -ne 0) {
    $solutions = @($solutions | Where-Object { $_.Name.StartsWith(('{0:00}_' -f $Problem)) })
}
$expectedCount = if ($Problem -eq 0) { $testCases.Count } else { 1 }
if ($solutions.Count -ne $expectedCount) {
    throw "Expected $expectedCount solution files, found $($solutions.Count)."
}

foreach ($tool in @('javac', 'java')) {
    Get-Command $tool -CommandType Application | Out-Null
}
$build = Join-Path ([System.IO.Path]::GetTempPath()) ('leetcode-java-' + [guid]::NewGuid())
New-Item -ItemType Directory -Path $build | Out-Null
try {
    $tested = @()
    foreach ($solution in $solutions) {
        $number = [int]($solution.BaseName.Split('_')[0])
        if (!$testCases.ContainsKey($number) -or $tested -contains $number) {
            throw "Missing test or duplicate problem number for $($solution.Name)."
        }
        $output = Join-Path $build $number
        New-Item -ItemType Directory -Path $output | Out-Null
        $testFile = Join-Path $output 'SolutionCheck.java'
        $setup = if ($number -eq 5) { '' } else { 'Solution s = new Solution();' }
        @"
class SolutionCheck {
    public static void main(String[] args) {
        $setup
        $($testCases[$number])
    }
}
"@ | Set-Content -LiteralPath $testFile -Encoding Ascii
        & javac -encoding UTF-8 -d $output $solution.FullName $testFile
        if ($LASTEXITCODE -ne 0) { throw "Compilation failed for $($solution.Name)." }
        & java -ea -cp $output SolutionCheck
        if ($LASTEXITCODE -ne 0) { throw "Tests failed for $($solution.Name)." }
        $tested += $number
        Write-Output "PASS $($solution.BaseName)"
    }
    Write-Output "Passed $($tested.Count) of $expectedCount problems."
}
finally {
    foreach ($directory in Get-ChildItem -LiteralPath $build -Directory) {
        Get-ChildItem -LiteralPath $directory.FullName -File | Remove-Item
        Remove-Item -LiteralPath $directory.FullName
    }
    Remove-Item -LiteralPath $build
}
