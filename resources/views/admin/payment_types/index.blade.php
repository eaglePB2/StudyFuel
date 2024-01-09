@extends('layouts.vertical', ['title' => 'Payment Types', 'mode' => $mode ?? '', 'demo' => $demo ?? ''])

@section('css')
    @vite(['node_modules/admin-resources/rwd-table/rwd-table.min.css', 'node_modules/datatables.net-bs5/css/dataTables.bootstrap5.min.css', 'node_modules/datatables.net-responsive-bs5/css/responsive.bootstrap5.min.css', 'node_modules/datatables.net-fixedcolumns-bs5/css/fixedColumns.bootstrap5.min.css', 'node_modules/datatables.net-fixedheader-bs5/css/fixedHeader.bootstrap5.min.css', 'node_modules/datatables.net-buttons-bs5/css/buttons.bootstrap5.min.css', 'node_modules/datatables.net-select-bs5/css/select.bootstrap5.min.css'])

    <!-- Custom CSS to design the pagination layout -->
    <link href="{{ asset('css/datatables-pagination.css') }}" rel="stylesheet">
@endsection

@section('content')
    @include('layouts.shared/page-title', ['sub_title' => 'Payment Types', 'page_title' => 'Index'])

    <div class="row">
        <div class="col-12 float-right p-3">
            {{-- <div class="row pb-1">
                <div class="col-9"></div>
                <div class="col-3">
                    <button type="button" class="btn btn-primary float-end" data-bs-toggle="modal"
                        data-bs-target="#create-modal">
                        Create Payment Type
                    </button>
                </div>
            </div> --}}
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
                                            <th>Deleted Date</th>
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
                                                <td style="vertical-align: middle">{{ $method->deleted_at ?? '---' }}</td>
                                                <td style="vertical-align: middle; width: 10rem; display: block">
                                                    <div class="d-flex flex-wrap gap-2">
                                                        @if ($method->deleted_at == null)
                                                            <button type="button" class="btn btn-light p-1 deleteButton" data-method-id="{{ $method->id }}"><i class="mdi mdi-lock"></i>
                                                                <span class="d-none d-md-inline-block">Disable</span></button>
                                                        @elseif($method->deleted_at != null)
                                                            <button id="restoreButton" type="button" class="btn btn-light p-1 restoreButton" data-method-id="{{ $method->id }}"><i class="mdi mdi-lock-open"></i>
                                                                <span class="d-none d-md-inline-block">Enable</span></button>
                                                            </button>
                                                        @endif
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
@endsection

@push('script')
    <!--Delete part -->
    <script>
        let ajaxRequestDelete;
        // Attach a click event listener to the delete button
        document.querySelectorAll('.deleteButton').forEach(function(button) {
            button.addEventListener('click', function() {
                var methodId = this.getAttribute('data-method-id');

                // Use Laravel Blade syntax to generate the URL
                var actionUrl = "{{ route('method.destroy', ['method' => ':methodId']) }}";

                // Replace the placeholder with the actual method ID
                actionUrl = actionUrl.replace(':methodId', methodId);

                var url = actionUrl;

                // Use SweetAlert2 to show a confirmation dialog
                Swal.fire({
                    title: 'Are you sure?',
                    text: 'You can only restore this payment method if you have Super Admin privileges!',
                    icon: 'warning',
                    showCancelButton: true,
                    confirmButtonColor: '#3085d6',
                    cancelButtonColor: '#d33',
                    confirmButtonText: 'Yes, delete it!'
                }).then((result) => {
                    // If the user clicks 'Yes', perform the delete action
                    if (result.isConfirmed) {
                        Swal.fire({
                            // icon: 'info',
                            title: 'Processing...',
                            text: 'Please wait while we are processing your request.',
                            showCloseButton: false,
                            showCancelButton: false,
                            showConfirmButton: false, // Hide the OK button
                            allowOutsideClick: false,
                            allowEscapeKey: false,
                            allowEnterKey: false,
                            timerProgressBar: true,
                            willOpen: () => {
                                Swal.showLoading();
                                // Make the AJAX request
                                ajaxRequestDelete = $.ajax({
                                    url: url,
                                    method: 'DELETE',
                                    data: {
                                        _token: '{{ csrf_token() }}'
                                    },
                                    success: function(response) {
                                        // Close the loading Swal.fire
                                        Swal.close();

                                        // console.log(response);
                                        // Display a success SweetAlert2 notification
                                        Swal.fire({
                                            icon: 'success',
                                            title: 'Success!',
                                            text: response
                                                .success,
                                            timer: 30000,
                                        }).then((result) => {
                                            // Reload the page
                                            location.reload();
                                        });

                                    },
                                    error: function(xhr, status, error) {
                                        // Close the loading Swal.fire
                                        Swal.close();

                                        // Handle error and show SweetAlert2 message with all error messages
                                        const errorMessages = xhr
                                            .responseJSON.errors;
                                        const formattedErrorMessages =
                                            errorMessages ? errorMessages
                                            .join('<br>') : 'Unknown error';
                                        Swal.fire({
                                            icon: 'error',
                                            title: 'Error!',
                                            html: formattedErrorMessages,
                                            timer: 30000,
                                            showCloseButton: true,
                                        });
                                    }
                                });
                            }
                        });
                    }
                });
            });
        });
    </script>
@endpush


@push('script')
    <!--Restore part -->
    <script>
        let ajaxRequestRestore;
        // Attach a click event listener to the restore button
        document.querySelectorAll('.restoreButton').forEach(function(button) {
            button.addEventListener('click', function() {
                var methodId = this.getAttribute('data-method-id');

                //debug
                // console.log(methodId);

                // Use Laravel Blade syntax to generate the URL
                var actionUrl = "{{ route('method.restore', ['method' => ':methodId']) }}";

                // Replace the placeholder with the actual partner ID
                actionUrl = actionUrl.replace(':methodId', methodId);

                var url = actionUrl;

                //debug
                // console.log(url);

                // Use SweetAlert2 to show a confirmation dialog
                Swal.fire({
                    title: 'Are you sure?',
                    text: 'You will be able to restore this partner!',
                    icon: 'warning',
                    showCancelButton: true,
                    confirmButtonColor: '#3085d6',
                    cancelButtonColor: '#d33',
                    confirmButtonText: 'Yes, Restore it!'
                }).then((result) => {
                    // If the user clicks 'Yes', perform the restore action
                    if (result.isConfirmed) {
                        Swal.fire({
                            // icon: 'info',
                            title: 'Processing...',
                            text: 'Please wait while we are processing your request.',
                            showCloseButton: false,
                            showCancelButton: false,
                            showConfirmButton: false, // Hide the OK button
                            allowOutsideClick: false,
                            allowEscapeKey: false,
                            allowEnterKey: false,
                            timerProgressBar: true,
                            willOpen: () => {
                                Swal.showLoading();
                                // Make the AJAX request
                                ajaxRequestRestore = $.ajax({
                                    url: url,
                                    method: 'GET',
                                    success: function(response) {
                                        // Close the loading Swal.fire
                                        Swal.close();

                                        Swal.fire({
                                            icon: 'success',
                                            title: 'Success!',
                                            text: response.success,
                                            timer: 30000,
                                        }).then((result) => {
                                            // Reload the page
                                            location.reload();
                                        });
                                    },
                                    error: function(xhr, status, error) {
                                        // Close the loading Swal.fire
                                        Swal.close();
                                        // Handle error and show SweetAlert2 message with all error messages
                                        const errorMessages = xhr
                                            .responseJSON.errors;
                                        // console.log(errorMessages);
                                        const formattedErrorMessages =
                                            errorMessages ? errorMessages
                                            .join('<br>') : 'Unknown error';
                                        Swal.fire({
                                            icon: 'error',
                                            title: 'Error!',
                                            html: formattedErrorMessages,
                                            timer: 30000,
                                            showCloseButton: true,
                                        });
                                    }
                                });
                            }
                        });
                    }
                });
            });
        });
    </script>
@endpush
