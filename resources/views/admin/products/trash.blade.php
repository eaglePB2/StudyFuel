@extends('layouts.vertical', ['title' => 'Products Trashed', 'mode' => $mode ?? '', 'demo' => $demo ?? ''])

@section('css')
    @vite(['node_modules/admin-resources/rwd-table/rwd-table.min.css', 'node_modules/datatables.net-bs5/css/dataTables.bootstrap5.min.css', 'node_modules/datatables.net-responsive-bs5/css/responsive.bootstrap5.min.css', 'node_modules/datatables.net-fixedcolumns-bs5/css/fixedColumns.bootstrap5.min.css', 'node_modules/datatables.net-fixedheader-bs5/css/fixedHeader.bootstrap5.min.css', 'node_modules/datatables.net-buttons-bs5/css/buttons.bootstrap5.min.css', 'node_modules/datatables.net-select-bs5/css/select.bootstrap5.min.css'])

    <!-- Custom CSS to design the pagination layout -->
    <link href="{{ asset('css/datatables-pagination.css') }}" rel="stylesheet">
@endsection

@section('content')
    @include('layouts.shared/page-title', ['sub_title' => 'Product', 'page_title' => 'Index'])

    <div class="row">
        <div class="col-12">
            <div class="row pb-1">
                <div class="col-9"></div>
                <div class="col-3">
                    <a href="{{ route('product.index') }}" class="btn btn-primary float-end">
                        Return to the Product Page
                    </a>
                </div>
            </div>

            <div class="card">
                <div class="card-body">
                    <div class="responsive-table-plugin">
                        <div class="table-rep-plugin">
                            <div class="table-responsive" data-pattern="priority-columns">
                                <table id="trashed-datatable" class="table table-striped dt-responsive nowrap w-100">
                                    <thead>
                                        <tr>
                                            <th>Product ID</th>
                                            <th>Partner ID</th>
                                            <th>Partner Name</th>
                                            <th>Tags</th>
                                            <th>Description</th>
                                            <th>Price</th>
                                            <th>Capsule Image</th>
                                            <th>Duration</th>
                                            <th>Status</th>
                                            <th>Deleted Date</th>
                                            <th class="no-sort text-center" style="width: 10rem">Action</th>
                                        </tr>
                                    </thead>

                                    <tbody>
                                        @foreach ($products as $product)
                                            <tr>
                                                <td style="vertical-align: middle">{{ $product->id ?? '---' }}</td>
                                                <td style="vertical-align: middle">{{ $product->partner_id ?? '---' }}</td>
                                                <td style="vertical-align: middle">
                                                    {{ $product->partner->partner_name ?? '---' }}</td>
                                                <td style="vertical-align: middle">{{ $product->tags ?? '---' }}</td>
                                                <td style="vertical-align: middle">{{ $product->description ?? '---' }}</td>
                                                <td style="vertical-align: middle">{{ $product->price ?? '---' }}</td>
                                                <td style="vertical-align: middle"><img
                                                        src="{{ asset($product->capsule_image) }}" alt="Capsule Image"
                                                        height="50"></td>
                                                <td style="vertical-align: middle">{{ $product->duration ?? '---' }}</td>
                                                <td style="vertical-align: middle">{{ $product->status ?? '---' }}</td>
                                                <td style="vertical-align: middle">{{ $product->deleted_at ?? '---' }}</td>
                                                <td style="vertical-align: middle; width: 10rem; display: block">
                                                    <div class="d-flex flex-wrap gap-2 justify-content-center">
                                                        <button id="restoreButton" type="button"
                                                            class="btn btn-light p-1 restoreButton"
                                                            data-product-id="{{ $product->id }}"><i
                                                                class="ri-history-line"></i>
                                                            <span class="d-none d-md-inline-block">Restore</span></button>
                                                        </button>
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
@endsection

@section('script')
    @vite(['resources/js/pages/datatable.init.js'])
@endsection

@push('script')
    <!-- Restore part -->
    <script>
        let ajaxRequestRestore;

        // Attach a click event listener to the restore button
        document.querySelectorAll('.restoreButton').forEach(function(button) {
            button.addEventListener('click', function() {
                var productId = this.getAttribute('data-product-id');

                // Use Laravel Blade syntax to generate the URL
                var actionUrl = "{{ route('product.restore', ['product' => ':productId']) }}";

                // Replace the placeholder with the actual product ID
                actionUrl = actionUrl.replace(':productId', productId);

                var url = actionUrl;

                // Use SweetAlert2 to show a confirmation dialog
                Swal.fire({
                    title: 'Are you sure?',
                    text: 'You will be able to restore this product!',
                    icon: 'warning',
                    showCancelButton: true,
                    confirmButtonColor: '#3085d6',
                    cancelButtonColor: '#d33',
                    confirmButtonText: 'Yes, Restore it!'
                }).then((result) => {
                    // If the user clicks 'Yes', perform the restore action
                    if (result.isConfirmed) {
                        Swal.fire({
                            title: 'Processing...',
                            text: 'Please wait while we are processing your request.',
                            showCloseButton: false,
                            showCancelButton: false,
                            showConfirmButton: false,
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
                                            timer: 5000,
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
                                            timer: 5000,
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
