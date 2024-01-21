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
                    <h2 class="my-2">{{$totalproduct}}</h2>
                    <p class="mb-0">
                        <span class="badge bg-white bg-opacity-10 me-1"></span>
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
                    <h2 class="my-2">MYR {{$revenue}}</h2>
                    <p class="mb-0">
                        <span class="badge bg-white bg-opacity-10 me-1">18.25%</span>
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
                    <h2 class="my-2">{{$totalorder}}</h2>
                    <p class="mb-0">
                        <span class="badge bg-white bg-opacity-25 me-1">-5.75%</span>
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
                    <h2 class="my-2">{{$totaluser}}</h2>
                    <p class="mb-0">
                        <span class="badge bg-white bg-opacity-10 me-1">8.21%</span>
                        <span class="text-nowrap">Since last month</span>
                    </p>
                </div>
            </div>
        </div> <!-- end col-->
    </div>

    <div class="row">
        <div class="col-lg-8">
            <div class="card">
                <div class="card-body">
                    <div class="card-widgets">
                        <a href="javascript:;" data-bs-toggle="reload"><i class="ri-refresh-line"></i></a>
                        <a data-bs-toggle="collapse" href="#weeklysales-collapse" role="button" aria-expanded="false"
                            aria-controls="weeklysales-collapse"><i class="ri-subtract-line"></i></a>
                        <a href="#" data-bs-toggle="remove"><i class="ri-close-line"></i></a>
                    </div>
                    <h5 class="header-title mb-0">Weekly Sales Report</h5>

                    <div id="weeklysales-collapse" class="collapse pt-3 show">
                        <div dir="ltr">
                            <div id="revenue-chart" class="apex-charts" data-colors="#3bc0c3,#1a2942,#d1d7d973"></div>
                        </div>

                        <div class="row text-center">
                            <div class="col">
                                <p class="text-muted mt-3">Current Week</p>
                                <h3 class=" mb-0">
                                    <span>$506.54</span>
                                </h3>
                            </div>
                            <div class="col">
                                <p class="text-muted mt-3">Previous Week</p>
                                <h3 class=" mb-0">
                                    <span>$305.25 </span>
                                </h3>
                            </div>
                            <div class="col">
                                <p class="text-muted mt-3">Conversation</p>
                                <h3 class=" mb-0">
                                    <span>3.27%</span>
                                </h3>
                            </div>
                            <div class="col">
                                <p class="text-muted mt-3">Customers</p>
                                <h3 class=" mb-0">
                                    <span>3k</span>
                                </h3>
                            </div>
                        </div>
                    </div>

                </div> <!-- end card-body-->
            </div> <!-- end card-->
        </div> <!-- end col-->
        <div class="col-lg-4">
            <div class="card">
                <div class="card-body">
                    <div class="card-widgets">
                        <a href="javascript:;" data-bs-toggle="reload"><i class="ri-refresh-line"></i></a>
                        <a data-bs-toggle="collapse" href="#yearly-sales-collapse" role="button" aria-expanded="false"
                            aria-controls="yearly-sales-collapse"><i class="ri-subtract-line"></i></a>
                        <a href="#" data-bs-toggle="remove"><i class="ri-close-line"></i></a>
                    </div>
                    <h5 class="header-title mb-0">Yearly Sales Report</h5>

                    <div id="yearly-sales-collapse" class="collapse pt-3 show">
                        <div dir="ltr">
                            <div id="yearly-sales-chart" class="apex-charts" data-colors="#3bc0c3,#1a2942,#d1d7d973">
                            </div>
                        </div>
                        <div class="row text-center">
                            <div class="col">
                                <p class="text-muted mt-3 mb-2">Quarter 1</p>
                                <h4 class="mb-0">$56.2k</h4>
                            </div>
                            <div class="col">
                                <p class="text-muted mt-3 mb-2">Quarter 2</p>
                                <h4 class="mb-0">$42.5k</h4>
                            </div>
                            <div class="col">
                                <p class="text-muted mt-3 mb-2">All Time</p>
                                <h4 class="mb-0">$102.03k</h4>
                            </div>
                        </div>
                    </div>

                </div> <!-- end card-body-->
            </div> <!-- end card-->
        </div> <!-- end col--> --
    </div>
    <!-- end row -->

    <div class="col-xl-8">
        <!-- Todo-->
        <div class="card">
            <div class="card-body p-0">
                <div class="p-3">
                    <div class="card-widgets">
                        <a href="javascript:;" data-bs-toggle="reload"><i class="ri-refresh-line"></i></a>
                        <a data-bs-toggle="collapse" href="#yearly-sales-collapse" role="button" aria-expanded="false"
                            aria-controls="yearly-sales-collapse"><i class="ri-subtract-line"></i></a>
                        <a href="#" data-bs-toggle="remove"><i class="ri-close-line"></i></a>
                    </div>
                    <h5 class="header-title mb-0">Projects</h5>
                </div>

                <div id="yearly-sales-collapse" class="collapse show">

                    <div class="table-responsive">
                        <table class="table table-nowrap table-hover mb-0">
                            <thead>
                                <tr>
                                    <th>#</th>
                                    <th>Project Name</th>
                                    <th>Start Date</th>
                                    <th>Due Date</th>
                                    <th>Status</th>
                                    <th>Assign</th>
                                </tr>
                            </thead>
                            <tbody>
                                <tr>
                                    <td>1</td>
                                    <td>Velonic Admin v1</td>
                                    <td>01/01/2015</td>
                                    <td>26/04/2015</td>
                                    <td><span class="badge bg-info-subtle text-info">Released</span></td>
                                    <td>Techzaa Studio</td>
                                </tr>
                                <tr>
                                    <td>2</td>
                                    <td>Velonic Frontend v1</td>
                                    <td>01/01/2015</td>
                                    <td>26/04/2015</td>
                                    <td><span class="badge bg-info-subtle text-info">Released</span></td>
                                    <td>Techzaa Studio</td>
                                </tr>
                                <tr>
                                    <td>3</td>
                                    <td>Velonic Admin v1.1</td>
                                    <td>01/05/2015</td>
                                    <td>10/05/2015</td>
                                    <td><span class="badge bg-pink-subtle text-pink">Pending</span></td>
                                    <td>Techzaa Studio</td>
                                </tr>
                                <tr>
                                    <td>4</td>
                                    <td>Velonic Frontend v1.1</td>
                                    <td>01/01/2015</td>
                                    <td>31/05/2015</td>
                                    <td><span class="badge bg-purple-subtle text-purple">Work in Progress</span></td>
                                    <td>Techzaa Studio</td>
                                </tr>
                                <tr>
                                    <td>5</td>
                                    <td>Velonic Admin v1.3</td>
                                    <td>01/01/2015</td>
                                    <td>31/05/2015</td>
                                    <td><span class="badge bg-warning-subtle text-warning">Coming soon</span></td>
                                    <td>Techzaa Studio</td>
                                </tr>

                                <tr>
                                    <td>6</td>
                                    <td>Velonic Admin v1.3</td>
                                    <td>01/01/2015</td>
                                    <td>31/05/2015</td>
                                    <td><span class="badge bg-primary-subtle text-primary">Coming soon</span></td>
                                    <td>Techzaa Studio</td>
                                </tr>

                                <tr>
                                    <td>7</td>
                                    <td>Velonic Admin v1.3</td>
                                    <td>01/01/2015</td>
                                    <td>31/05/2015</td>
                                    <td><span class="badge bg-danger-subtle text-danger">Cool</span></td>
                                    <td>Techzaa Studio</td>
                                </tr>

                            </tbody>
                        </table>
                    </div>
                </div>
            </div>
        </div> <!-- end card-->
    </div> <!-- end col-->
    </div>
    <!-- end row -->
@endsection

@section('script')
    @vite(['resources/js/pages/dashboard.js'])
@endsection
