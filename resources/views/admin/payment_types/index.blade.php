@extends('layouts.vertical', ['title' => 'Responsive Table', 'mode' => $mode ?? '', 'demo' => $demo ?? ''])

@section('css')
    @vite(['node_modules/admin-resources/rwd-table/rwd-table.min.css', 'node_modules/datatables.net-bs5/css/dataTables.bootstrap5.min.css', 'node_modules/datatables.net-responsive-bs5/css/responsive.bootstrap5.min.css', 'node_modules/datatables.net-fixedcolumns-bs5/css/fixedColumns.bootstrap5.min.css', 'node_modules/datatables.net-fixedheader-bs5/css/fixedHeader.bootstrap5.min.css', 'node_modules/datatables.net-buttons-bs5/css/buttons.bootstrap5.min.css', 'node_modules/datatables.net-select-bs5/css/select.bootstrap5.min.css'])

    <!-- Custom CSS to design the pagination layout -->
    <link href="{{ asset('css/datatables-pagination.css') }}" rel="stylesheet">
@endsection

@section('content')
    @include('layouts.shared/page-title', ['sub_title' => 'Payment Types', 'page_title' => 'Index'])

    <div class="row">
        <div class="col-12 float-right p-3">
            <div class="row pb-1">
                <div class="col-9"></div>
                <div class="col-3">
                    <button type="button" class="btn btn-primary float-end" data-bs-toggle="modal"
                        data-bs-target="#create-modal">
                        Create Payment Type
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
                                            <th>Name</th>
                                            <th>Created Date</th>
                                            <th>Last Modified</th>
                                            <th style="width: 10rem">Action</th>
                                        </tr>
                                    </thead>

                                    <tbody>
                                        @foreach ($methods as $method)
                                            <tr class="w-100">
                                                <td style="vertical-align: middle">{{ $method->id ?? '---' }}</td>
                                                <td style="vertical-align: middle">{{ $method->name ?? '---' }}</td>
                                                <td style="vertical-align: middle">{{ $method->created_at ?? '---' }}</td>
                                                <td style="vertical-align: middle">{{ $method->updated_at ?? '---' }}</td>
                                                <td style="vertical-align: middle; width: 10rem; display: block">
                                                    <div class="d-flex flex-wrap gap-2">
                                                        <button type="button" class="btn btn-light p-1 deleteButton"
                                                            data-method-id="{{ $method->id }}"><i
                                                                class="ri-delete-bin-line"></i></button>
                                                        {{-- Additional buttons as needed --}}
                                                    </div>
                                                </td>
                                            </tr>
                                        @endforeach
                                    </tbody>
                                </table>
                            </div>
                        </div>
                    </div>
                </div> <!-- end card body-->
            </div> <!-- end card -->
        </div> <!-- end row -->
    </div>

    <!-- Our Modal Contents-->
    {{-- Include modals as needed --}}
@endsection

@section('script')
    @vite(['resources/js/pages/datatable.init.js'])
    <script src="{{ asset('js/sweetalert2-delete.js') }}"></script>
    <script>
        document.querySelectorAll('.deleteButton').forEach(function (button) {
            button.addEventListener('click', function () {
                var methodId = this.getAttribute('data-method-id');

                // Use Laravel Blade syntax to generate the URL
                var actionUrl = "{{ route('payment_method.destroy', ['payment_method' => ':methodId']) }}";

                // Replace the placeholder with the actual method ID
                actionUrl = actionUrl.replace(':methodId', methodId);

                var url = actionUrl;

                // Your existing SweetAlert2 and AJAX delete logic here...
            });
        });
    </script>
@endsection
