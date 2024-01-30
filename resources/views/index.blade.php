@extends('layouts.vertical', ['title' => 'Dashboard', 'mode' => $mode ?? '', 'demo' => $demo ?? ''])

@section('content')
    @include('layouts.shared/page-title', ['sub_title' => 'Menu', 'page_title' => 'Dashboard'])

    <div class="row">
        <div class="col-xxl-3 col-sm-6">
            <div class="card widget-flat text-bg-pink">
                <div class="card-body">
                    <div class="float-end">
                        <i class="ri-eye-line widget-icon"></i>
                    </div>
                    <h6 class="text-uppercase mt-0" title="Customers">Total Products</h6>
                    <h2 class="my-2">
                        @if ($totalproduct > 1000)
                            <span>{{ number_format($totalproduct / 1000, 2) }}K</span>
                        @else
                            {{ $totalproduct }}
                        @endif
                    </h2>
                    <p class="mb-0">
                        <span class="badge bg-white bg-opacity-10 me-1">{{ $percentageProduct }}%</span>
                        <span class="text-nowrap">Since last month</span>
                    </p>
                </div>
            </div>
        </div> <!-- end col-->

        <div class="col-xxl-3 col-sm-6">
            <div class="card widget-flat text-bg-purple">
                <div class="card-body">
                    <div class="float-end">
                        <i class="ri-wallet-2-line widget-icon"></i>
                    </div>
                    <h6 class="text-uppercase mt-0" title="Customers">Total Revenue</h6>
                    <h2 class="my-2">MYR
                        @if ($revenue > 1000)
                            <span>{{ number_format($revenue / 1000, 2) }}K</span>
                        @else
                            {{ $revenue }}
                        @endif
                    </h2>
                    <p class="mb-0">
                        <span class="badge bg-white bg-opacity-10 me-1">{{ $percentageRevenue }}%</span>
                        <span class="text-nowrap">Since last month</span>
                    </p>
                </div>
            </div>
        </div> <!-- end col-->

        <div class="col-xxl-3 col-sm-6">
            <div class="card widget-flat text-bg-info">
                <div class="card-body">
                    <div class="float-end">
                        <i class="ri-shopping-basket-line widget-icon"></i>
                    </div>
                    <h6 class="text-uppercase mt-0" title="Customers">Total Orders</h6>
                    <h2 class="my-2">
                        @if ($totalorder > 1000)
                            <span>{{ number_format($totalorder / 1000, 2) }}K</span>
                        @else
                            {{ $totalorder }}
                        @endif
                    </h2>
                    <p class="mb-0">
                        <span class="badge bg-white bg-opacity-25 me-1">{{ $percentageOrder }}%</span>
                        <span class="text-nowrap">Since last month</span>
                    </p>
                </div>
            </div>
        </div> <!-- end col-->

        <div class="col-xxl-3 col-sm-6">
            <div class="card widget-flat text-bg-primary">
                <div class="card-body">
                    <div class="float-end">
                        <i class="ri-group-2-line widget-icon"></i>
                    </div>
                    <h6 class="text-uppercase mt-0" title="Customers">Total Members</h6>
                    <h2 class="my-2">
                        @if ($totaluser > 1000)
                            <span>{{ number_format($totaluser / 1000, 2) }}K</span>
                        @else
                            {{ $totaluser }}
                        @endif
                    </h2>
                    <p class="mb-0">
                        <span class="badge bg-white bg-opacity-10 me-1">8.21%</span>
                        <span class="text-nowrap">Since last month</span>
                    </p>
                </div>
            </div>
        </div> <!-- end col-->
    </div>

    <div class="row">
        <div class="col-lg-12">
            <div class="card">
                <div class="card-body">
                    <div class="card-widgets">
                        <a data-bs-toggle="collapse" href="#weeklysales-collapse" role="button" aria-expanded="false" aria-controls="weeklysales-collapse"><i class="ri-subtract-line"></i></a>
                        <a href="#" data-bs-toggle="remove"><i class="ri-close-line"></i></a>
                    </div>
                    <h5 class="header-title mb-0">Weekly Sales Report</h5>

                    <div id="weeklysales-collapse" class="collapse pt-3 show">
                        <div dir="ltr">
                            <div id="revenue-chart" class="apex-charts" data-url="{{ route('dashboard.weeklyChartData') }}" data-colors="#3bc0c3,#1a2942,#d1d7d973"></div>
                        </div>
                    </div>

                    <div class="row text-center">
                        <div class="col">
                            <p class="text-muted mt-3">Current Week</p>
                            <h3 class="mb-0">
                                @if ($currentWeekTotal > 1000)
                                    <span>RM {{ number_format($currentWeekTotal / 1000, 2) }}K</span>
                                @else
                                    <span>RM {{ number_format($currentWeekTotal, 2) }}</span>
                                @endif
                            </h3>
                        </div>
                        <div class="col">
                            <p class="text-muted mt-3">Profit for Current Week</p>
                            <h3 class="mb-0">
                                @if ($currentWeekProfit > 1000)
                                    <span>RM {{ number_format($currentWeekProfit / 1000, 2) }}K</span>
                                @else
                                    <span>RM {{ number_format($currentWeekProfit, 2) }}</span>
                                @endif
                            </h3>
                        </div>
                        <div class="col">
                            <p class="text-muted mt-3">Previous Week</p>
                            <h3 class="mb-0">
                                @if ($previousWeekTotal > 1000)
                                    <span>RM {{ number_format($previousWeekTotal / 1000, 2) }}K</span>
                                @else
                                    <span>RM {{ number_format($previousWeekTotal, 2) }}</span>
                                @endif
                            </h3>
                        </div>
                        <div class="col">
                            <p class="text-muted mt-3">Profit for Previous Week</p>
                            <h3 class="mb-0">
                                @if ($previousWeekProfit > 1000)
                                    <span>RM {{ number_format($previousWeekProfit / 1000, 2) }}K</span>
                                @else
                                    <span>RM {{ number_format($previousWeekProfit, 2) }}</span>
                                @endif
                            </h3>
                        </div>
                        <div class="col">
                            <p class="text-muted mt-3">Weekly Growth</p>
                            <h3 class="mb-0">
                                <span>{{ $weeklyGrowthRate }}%</span>
                            </h3>
                        </div>
                        <div class="col">
                            <p class="text-muted mt-3">Weekly Orders</p>
                            <h3 class="mb-0">
                                @if($weeklyOrderCount > 1000)
                                    <span>{{ number_format($weeklyOrderCount / 1000, 2) }}K</span>
                                @else
                                    <span>{{ $weeklyOrderCount }}</span>
                                @endif
                            </h3>
                        </div>
                    </div>
                </div> <!-- end card-body-->
            </div> <!-- end card-->
        </div> <!-- end col-->

        <div class="col-lg-12">
            <div class="card">
                <div class="card-body">
                    <div class="card-widgets">
                        <a data-bs-toggle="collapse" href="#monthly-sales-collapse" role="button" aria-expanded="false" aria-controls="monthly-sales-collapse"><i class="ri-subtract-line"></i></a>
                        <a href="#" data-bs-toggle="remove"><i class="ri-close-line"></i></a>
                    </div>
                    <h5 class="header-title mb-0">Monthly Sales Report</h5>

                    <div id="monthly-sales-collapse" class="collapse pt-3 show">
                        <div dir="ltr">
                            <div id="monthly-bar" class="apex-charts" data-url="{{ route('dashboard.monthlyChartData') }}" data-colors="#4489e4"></div>
                        </div>
                    </div>
                    <div class="row text-center">
                        <div class="col">
                            <p class="text-muted mt-3">Current Month</p>
                            <h3 class="mb-0">
                                @if ($currentMonthTotal > 1000)
                                    <span>RM {{ number_format($currentMonthTotal / 1000, 2) }}K</span>
                                @else
                                    <span>RM {{ number_format($currentMonthTotal, 2) }}</span>
                                @endif
                            </h3>
                        </div>
                        <div class="col">
                            <p class="text-muted mt-3">Profit for Current Month</p>
                            <h3 class="mb-0">
                                @if ($currentMonthProfit > 1000)
                                    <span>RM {{ number_format($currentMonthProfit / 1000, 2) }}K</span>
                                @else
                                    <span>RM {{ number_format($currentMonthProfit, 2) }}</span>
                                @endif
                            </h3>
                        </div>
                        <div class="col">
                            <p class="text-muted mt-3">Previous Month</p>
                            <h3 class="mb-0">
                                @if ($previousMonthTotal > 1000)
                                    <span>RM {{ number_format($previousMonthTotal / 1000, 2) }}K</span>
                                @else
                                    <span>RM {{ number_format($previousMonthTotal, 2) }}</span>
                                @endif
                            </h3>
                        </div>
                        <div class="col">
                            <p class="text-muted mt-3">Profit for Previous Month</p>
                            <h3 class="mb-0">
                                @if ($previousMonthProfit > 1000)
                                    <span>RM {{ number_format($previousMonthProfit / 1000, 2) }}K</span>
                                @else
                                    <span>RM {{ number_format($previousMonthProfit, 2) }}</span>
                                @endif
                            </h3>
                        </div>
                        <div class="col">
                            <p class="text-muted mt-3">Monthly Growth</p>
                            <h3 class="mb-0">
                                <span>{{ $monthlyGrowthRate }}%</span>
                            </h3>
                        </div>
                        <div class="col">
                            <p class="text-muted mt-3">Monthly Orders</p>
                            <h3 class="mb-0">
                                @if ($monthlyOrderCount > 1000)
                                    <span>{{ number_format($monthlyOrderCount / 1000, 2) }}K</span>
                                @else
                                    <span>{{ $monthlyOrderCount }}</span>
                                @endif
                            </h3>
                        </div>
                    </div>
                </div> <!-- end card-body-->
            </div> <!-- end card-->
        </div> <!-- end col-->

        <div class="col-lg-12">
            <div class="card">
                <div class="card-body">
                    <div class="card-widgets">
                        <a data-bs-toggle="collapse" href="#yearly-sales-collapse" role="button" aria-expanded="false" aria-controls="yearly-sales-collapse"><i class="ri-subtract-line"></i></a>
                        <a href="#" data-bs-toggle="remove"><i class="ri-close-line"></i></a>
                    </div>
                    <h5 class="header-title mb-0">Yearly Sales Report</h5>

                    <div id="yearly-sales-collapse" class="collapse pt-3 show">
                        <div dir="ltr">
                            <div id="yearly-sales-chart" class="apex-charts" data-url="{{ route('dashboard.yearlyChartData') }}" data-colors="#3bc0c3,#1a2942,#d1d7d973">
                            </div>
                        </div>
                    </div>
                    <div class="row text-center">
                        <div class="col">
                            <p class="text-muted mt-3">Current Year</p>
                            <h3 class="mb-0">
                                @if ($currentYearTotal > 1000)
                                    <span>RM {{ number_format($currentYearTotal / 1000, 2) }}K</span>
                                @else
                                    <span>RM {{ number_format($currentYearTotal, 2) }}</span>
                                @endif
                            </h3>
                        </div>
                        <div class="col">
                            <p class="text-muted mt-3">Profit for Current Year</p>
                            <h3 class="mb-0">
                                @if ($currentYearProfit > 1000)
                                    <span>RM {{ number_format($currentYearProfit / 1000, 2) }}K</span>
                                @else
                                    <span>RM {{ number_format($currentYearProfit, 2) }}</span>
                                @endif
                            </h3>
                        </div>
                        <div class="col">
                            <p class="text-muted mt-3">Previous Year</p>
                            <h3 class="mb-0">
                                @if ($previousYearTotal > 1000)
                                    <span>RM {{ number_format($previousYearTotal / 1000, 2) }}K</span>
                                @else
                                    <span>RM {{ number_format($previousYearTotal, 2) }}</span>
                                @endif
                            </h3>
                        </div>
                        <div class="col">
                            <p class="text-muted mt-3">Profit for Previous Year</p>
                            <h3 class="mb-0">
                                @if ($previousYearProfit > 1000)
                                    <span>RM {{ number_format($previousYearProfit / 1000, 2) }}K</span>
                                @else
                                    <span>RM {{ number_format($previousYearProfit, 2) }}</span>
                                @endif
                            </h3>
                        </div>
                        <div class="col">
                            <p class="text-muted mt-3">Yearly Growth</p>
                            <h3 class="mb-0">
                                <span>{{ $yearlyGrowthRate }}%</span>
                            </h3>
                        </div>
                        <div class="col">
                            <p class="text-muted mt-3">Yearly Orders</p>
                            <h3 class="mb-0">
                                @if ($yearlyOrderCount > 1000)
                                    <span>{{ number_format($yearlyOrderCount / 1000, 2) }}K</span>
                                @else
                                    <span>{{ $yearlyOrderCount }}</span>
                                @endif
                            </h3>
                        </div>
                    </div>
                </div> <!-- end card-body-->
            </div> <!-- end card-->
        </div> <!-- end col-->
    </div>
    <!-- end row -->
@endsection

@section('script')
    @vite(['resources/js/pages/dashboard.js'])
@endsection
