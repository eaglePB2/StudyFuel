@extends('layouts.vertical', ['title' => 'Responsive Table', 'mode' => $mode ?? '', 'demo' => $demo ?? ''])

@section('css')
    @vite(['node_modules/admin-resources/rwd-table/rwd-table.min.css', 'node_modules/datatables.net-bs5/css/dataTables.bootstrap5.min.css', 'node_modules/datatables.net-responsive-bs5/css/responsive.bootstrap5.min.css', 'node_modules/datatables.net-fixedcolumns-bs5/css/fixedColumns.bootstrap5.min.css', 'node_modules/datatables.net-fixedheader-bs5/css/fixedHeader.bootstrap5.min.css', 'node_modules/datatables.net-buttons-bs5/css/buttons.bootstrap5.min.css', 'node_modules/datatables.net-select-bs5/css/select.bootstrap5.min.css'])

    <!--Custom CSS to design the pagination layout -->
    <link href="{{ asset('css/datatables-pagination.css') }}" rel="stylesheet">
@endsection


@section('content')
    @include('layouts.shared/page-title', ['sub_title' => 'Payment Details', 'page_title' => 'Index'])

    <div class="row">
        <div class="col-12 float-right p-3">
            <div class="row pb-1">
                <div class="col-9"></div>
                <div class="col-3">
                    <button type="button" class="btn btn-primary float-end" data-bs-toggle="modal" data-bs-target="#create-modal">
                        Create Payment Details
                    </button>
                </div>
            </div>

            <div class="card">
                <div class="card-body">
                    <div class="responsive-table-plugin">
                        <div class="table-rep-plugin">
                            <div class="table-responsive" data-pattern="priority-columns">
                                <table id="basic-datatable" class="table table-striped dt-responsive nowrap w-100">
                                    <thead>
                                        <tr>
                                            <th>ID</th>
                                            <th>Bank ID</th>
                                            <th>Account Name</th>
                                            <th>Account No</th>
                                            <th>User ID</th>
                                            <th>Created Date</th>
                                            <th>Last Modified</th>
                                            <th style="width: 10rem">Action</th>
                                        </tr>
                                    </thead>

                                    <tbody>
                                        <tr>
                                            <td style="vertical-align: middle">1</td>
                                            <td style="vertical-align: middle">101</td>
                                            <td style="vertical-align: middle">John Doe</td>
                                            <td style="vertical-align: middle">1234567890</td>
                                            <td style="vertical-align: middle">201</td>
                                            <td style="vertical-align: middle">2023-01-01</td>
                                            <td style="vertical-align: middle">2023-11-21</td>
                                            <td style="vertical-align: middle; width: 10rem; display: block">
                                                <div class="d-flex flex-wrap gap-2">
                                                    <button type="button" class="btn btn-light p-1"><i class="ri-delete-bin-line"></i></button>
                                                    <button type="button" class="btn btn-light p-1" data-bs-toggle="modal" data-bs-target="#edit-modal"><i class="ri-edit-2-line"></i>
                                                    </button>
                                                    <button type="button" class="btn btn-light p-1"><i class="ri-eye-line"></i></button>
                                                </div>
                                            </td>
                                        </tr>
                                        <!-- Add more rows as needed -->
                                    </tbody>
                                </table>
                            </div>
                        </div>
                    </div>
                </div> <!-- end card body-->
            </div> <!-- end card -->
        </div> <!-- end row -->

        <!--                    Checking the firebase link or not                   -->
        <?php
        // $auth = Firebase::project('studyfuel')->auth();
        // $users = $auth->listUsers($defaultMaxResults = 1000, $defaultBatchSize = 1000);


        //---------------Checking the firestore database link or not-----------------//
        //---- Create FireStore Client Object -----//

        // $firestore = app('firebase.firestore');
        // $database = $firestore->database();
        // $users = $database->collection('Users');
        // $documents = $users->documents();

        // dd($documents);
        // foreach ($documents as $document) {
        //     /** @var \Google\Cloud\Firestore\DocumentSnapshot $document */
        //     $data = $document->data();

        //     // Check if the "bio" field exists in the document
        //     if (isset($data['bio'])) {
        //         $bio = $data['bio'];

        //         // Do something with $bio (e.g., print it)
        //         echo "Bio: $bio\n";
        //     }
        // }
        //---------------Checking the firestore database link or not-----------------//
        ?>

        {{-- {{dd($auth)}} --}}


        {{-- @foreach ($users as $user)
            {{ $user->uid }} {{ $user->email }} <br>{{ dd($user) }}
        @endforeach --}}
        <!--                    Checking the firebase link or not                   -->


        <!-- Our Modal Contents-->
        @include('admin.payment_details.create')
        @include('admin.payment_details.edit')
    @endsection

    @section('script')
        @vite(['resources/js/pages/datatable.init.js'])
        <script src="{{ asset('js/sweetalert2-delete.js') }}"></script>
    @endsection
