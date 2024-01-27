<?php

namespace App\Http\Controllers;

use Carbon\Carbon;
use App\Models\Admin;
use App\Models\Order;
use App\Models\Member;
use App\Models\Product;
use App\Models\OrderItem;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;


class DashboardController extends Controller
{
    /**
     * Display a listing of the resource.
     */
    public function index()
    {
        //
        $totalproduct =  Product::count();
        $previousProduct = Product::where('created_at', '<', Carbon::now()->subDays(30))->count();
        $currentProduct = Product::where('created_at', '>=', Carbon::now()->subDays(30))->count();
        if ($previousProduct == 0) {
            $percentageProduct = 100;
        } else {
            $percentageProduct = ($currentProduct - $previousProduct) / $previousProduct * 100;
        }
        $totalorder = Order::count();
        $previousOrder = Order::where('created_at', '<', Carbon::now()->subDays(30))->count();
        $currentOrder = Order::where('created_at', '>=', Carbon::now()->subDays(30))->count();
        if ($previousOrder == 0) {
            $percentageOrder = 100;
        } else {
            $percentageOrder = ($currentOrder - $previousOrder) / $previousOrder * 100;
        }
        $totaluser = Member::count();
        $previousUser = Member::where('created_at', '<', Carbon::now()->subDays(30))->count();
        $currentUser = Member::where('created_at', '>=', Carbon::now()->subDays(30))->count();
        if ($previousUser == 0) {
            $percentageUser = 100;
        } else {
            $percentageUser = ($currentUser - $previousUser) / $previousUser * 100;
        }

        $revenue = Order::where('order_status_id', 6)->sum('total_price');
        $previousRevenue = Order::where('created_at', '<', Carbon::now()->subDays(30))->where('order_status_id', 6)->sum('total_price');
        $currentRevenue = Order::where('created_at', '>=', Carbon::now()->subDays(30))->where('order_status_id', 6)->sum('total_price');
        if ($previousRevenue == 0) {
            $percentageRevenue = 100;
        } else {
            $percentageRevenue = ($currentRevenue - $previousRevenue) / $previousRevenue * 100;
        }

        //--------------------------------------------------------------------------------------------------------------
        //For Weekly Sales Report
        //--------------------------------------------------------------------------------------------------------------
        // Calculate the start and end dates for the current and previous week
        $currentWeekStartDate = Carbon::now()->startOfWeek();
        $currentWeekEndDate = Carbon::now()->endOfWeek();

        $previousWeekStartDate = Carbon::now()->startOfWeek()->subWeek();
        $previousWeekEndDate = Carbon::now()->endOfWeek()->subWeek();

        // Fetch data from the database
        $currentWeekTotal = Order::whereBetween('created_at', [$currentWeekStartDate, $currentWeekEndDate])->where('order_status_id', 6)->sum('total_price');
        if ($currentWeekTotal == null) {
            $currentWeekTotal = 0;
        }
        $currentWeekProfit = $currentWeekTotal * 0.05;
        $previousWeekTotal = Order::whereBetween('created_at', [$previousWeekStartDate, $previousWeekEndDate])->where('order_status_id', 6)->sum('total_price');
        if ($previousWeekTotal == null) {
            $previousWeekTotal = 0;
        }
        $previousWeekProfit = $previousWeekTotal * 0.05;
        // Calculate Growth rate based on your logic
        $weeklyGrowthRate = $this->calculateGrowthRate($currentWeekTotal, $previousWeekTotal);
        $weeklyOrderCount = Order::whereBetween('created_at', [$currentWeekStartDate, $currentWeekEndDate])->where('order_status_id', 6)->count();

        //--------------------------------------------------------------------------------------------------------------
        //For Monthly Sales Report
        //--------------------------------------------------------------------------------------------------------------
        // Calculate the start and end dates for the current and previous month
        $currentMonthStartDate = Carbon::now()->startOfMonth();
        $currentMonthEndDate = Carbon::now()->endOfMonth();

        $previousMonthStartDate = Carbon::now()->startOfMonth()->subMonth();
        $previousMonthEndDate = Carbon::now()->endOfMonth()->subMonth();

        // Fetch data from the database
        $currentMonthTotal = Order::whereBetween('created_at', [$currentMonthStartDate, $currentMonthEndDate])->where('order_status_id', 6)->sum('total_price');
        if ($currentMonthTotal == null) {
            $currentMonthTotal = 0;
        }
        $currentMonthProfit = $currentMonthTotal * 0.05;
        $previousMonthTotal = Order::whereBetween('created_at', [$previousMonthStartDate, $previousMonthEndDate])->where('order_status_id', 6)->sum('total_price');
        if ($previousMonthTotal == null) {
            $previousMonthTotal = 0;
        }
        $previousMonthProfit = $previousMonthTotal * 0.05;
        // Calculate Growth rate based on your logic
        $monthlyGrowthRate = $this->calculateGrowthRate($currentMonthTotal, $previousMonthTotal);
        $monthlyOrderCount = Order::whereBetween('created_at', [$currentMonthStartDate, $currentMonthEndDate])->where('order_status_id', 6)->count();

        //--------------------------------------------------------------------------------------------------------------
        //For Yearly Sales Report
        //--------------------------------------------------------------------------------------------------------------
        // Calculate the start and end dates for the current and previous year
        $currentYearStartDate = Carbon::now()->startOfYear();
        $currentYearEndDate = Carbon::now()->endOfYear();

        $previousYearStartDate = Carbon::now()->startOfYear()->subYear();
        $previousYearEndDate = Carbon::now()->endOfYear()->subYear();

        // Fetch data from the database
        $currentYearTotal = Order::whereBetween('created_at', [$currentYearStartDate, $currentYearEndDate])->where('order_status_id', 6)->sum('total_price');
        if ($currentYearTotal == null) {
            $currentYearTotal = 0;
        }
        $currentYearProfit = $currentYearTotal * 0.05;
        $previousYearTotal = Order::whereBetween('created_at', [$previousYearStartDate, $previousYearEndDate])->where('order_status_id', 6)->sum('total_price');
        if ($previousYearTotal == null) {
            $previousYearTotal = 0;
        }
        $previousYearProfit = $previousYearTotal * 0.05;
        // Calculate Growth rate based on your logic
        $yearlyGrowthRate = $this->calculateGrowthRate($currentYearTotal, $previousYearTotal);
        $yearlyOrderCount = Order::whereBetween('created_at', [$currentYearStartDate, $currentYearEndDate])->where('order_status_id', 6)->count();



        return view('index', compact(
            'totalproduct',
            'percentageProduct',
            'totalorder',
            'percentageOrder',
            'totaluser',
            'percentageUser',
            'revenue',
            'percentageRevenue',
            'currentWeekTotal',
            'currentWeekProfit',
            'previousWeekTotal',
            'previousWeekProfit',
            'weeklyGrowthRate',
            'weeklyOrderCount',
            'currentMonthTotal',
            'currentMonthProfit',
            'previousMonthTotal',
            'previousMonthProfit',
            'monthlyGrowthRate',
            'monthlyOrderCount',
            'currentYearTotal',
            'currentYearProfit',
            'previousYearTotal',
            'previousYearProfit',
            'yearlyGrowthRate',
            'yearlyOrderCount'
        ));
    }

    public function getWeeklyChartData()
    {
        //For Weekly Sales Report
        // Calculate the start and end dates for the current and previous week
        $currentWeekStartDate = Carbon::now()->startOfWeek();
        $currentWeekEndDate = Carbon::now()->endOfWeek();

        // Fetch data from the database
        $currentWeekRevenue = Order::whereBetween('created_at', [$currentWeekStartDate, $currentWeekEndDate])->where('order_status_id', 6)->sum('total_price');
        if ($currentWeekRevenue == null) {
            $currentWeekRevenue = 0;
        } elseif ($currentWeekRevenue > 1000) {
            $currentWeekRevenue = $currentWeekRevenue / 1000;
        }
        $currentWeekProfit = $currentWeekRevenue * 0.05;
        // Prepare data for the chart
        $chartData = [
            'series' => [
                ['name' => 'Revenue', 'data' => [$currentWeekRevenue]],
                ['name' => 'Profit', 'data' => [$currentWeekProfit]],
            ],
        ];

        return response()->json($chartData);
    }

    public function getMonthlyChartData()
    {
        //For Monthly Sales Report
        // Calculate the start and end dates for the current and previous month
        $currentMonthStartDate = Carbon::now()->startOfMonth();
        $currentMonthEndDate = Carbon::now()->endOfMonth();

        // Fetch data from the database
        $currentMonthRevenue = Order::whereBetween('created_at', [$currentMonthStartDate, $currentMonthEndDate])->where('order_status_id', 6)->sum('total_price');
        if ($currentMonthRevenue == null) {
            $currentMonthRevenue = 0;
        } elseif ($currentMonthRevenue > 1000) {
            $currentMonthRevenue = $currentMonthRevenue / 1000;
        }
        $currentMonthProfit = $currentMonthRevenue * 0.05;

        // Prepare data for the chart
        $chartData = [
            'series' => [
                ['name' => 'Revenue', 'data' => [$currentMonthRevenue]],
                ['name' => 'Profit', 'data' => [$currentMonthProfit]],
            ],
        ];

        return response()->json($chartData);
    }

    public function getYearlyChartData()
    {
        //For Yearly Sales Report
        // Calculate the start and end dates for the current and previous year
        $currentYearStartDate = Carbon::now()->startOfYear();
        $currentYearEndDate = Carbon::now()->endOfYear();

        // Fetch data from the database
        $currentYearRevenue = Order::whereBetween('created_at', [$currentYearStartDate, $currentYearEndDate])->where('order_status_id', 6)->sum('total_price');
        if ($currentYearRevenue == null) {
            $currentYearRevenue = 0;
        } elseif ($currentYearRevenue > 1000) {
            $currentYearRevenue = $currentYearRevenue / 1000;
        }
        $currentYearProfit = $currentYearRevenue * 0.05;

        // Prepare data for the chart
        $chartData = [
            'series' => [
                ['name' => 'Revenue', 'data' => [$currentYearRevenue]],
                ['name' => 'Profit', 'data' => [$currentYearProfit]],
            ],
            'categories' => [date('Y')],
        ];

        // Calculate profit for the current year
        $chartData['series'][] = [
            'name' => 'Profit',
            'data' => [$currentYearRevenue * 0.05],
        ];

        // Fetch data for the previous years (up to two years back)
        for ($i = 1; $i <= 2; $i++) {
            $previousYearStartDate = Carbon::now()->startOfYear()->subYears($i + 1);
            $previousYearEndDate = Carbon::now()->endOfYear()->subYears($i + 1);

            $previousYearRevenue = Order::whereBetween('created_at', [$previousYearStartDate, $previousYearEndDate])
                ->where('order_status_id', 6)
                ->sum('total_price') ?? 0;

            // Add data for the previous year to the chartData
            $chartData['series'][0]['data'][] = $previousYearRevenue;

            // Calculate profit for the previous year and add it to the chartData
            $chartData['series'][1]['data'][] = $previousYearRevenue * 0.05;

            // Add the year to the categories
            $chartData['categories'][] = date('Y', strtotime("-$i year"));
        }
        // Sort the 'categories' and corresponding 'series' arrays in ascending order
        array_multisort($chartData['categories'], $chartData['series'][0]['data'], $chartData['series'][1]['data']);

        return response()->json($chartData);
    }

    // Example function to calculate Growth rate
    private function calculateGrowthRate($currentWeekTotal, $previousWeekTotal)
    {
        if ($previousWeekTotal == 0) {
            return 100; // Avoid division by zero
        }

        $percentageChange = (($currentWeekTotal - $previousWeekTotal) / $previousWeekTotal) * 100;

        return round($percentageChange, 2);
    }
}
