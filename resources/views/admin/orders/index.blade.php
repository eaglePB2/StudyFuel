@extends('layouts.vertical', ['title' => 'Orders', 'mode' => $mode ?? '', 'demo' => $demo ?? ''])

@section('css')
    @vite(['node_modules/admin-resources/rwd-table/rwd-table.min.css', 'node_modules/datatables.net-bs5/css/dataTables.bootstrap5.min.css', 'node_modules/datatables.net-responsive-bs5/css/responsive.bootstrap5.min.css', 'node_modules/datatables.net-fixedcolumns-bs5/css/fixedColumns.bootstrap5.min.css', 'node_modules/datatables.net-fixedheader-bs5/css/fixedHeader.bootstrap5.min.css', 'node_modules/datatables.net-buttons-bs5/css/buttons.bootstrap5.min.css', 'node_modules/datatables.net-select-bs5/css/select.bootstrap5.min.css'])

    <!--Custom CSS to design the pagination layout -->
    <link href="{{ asset('css/datatables-pagination.css') }}" rel="stylesheet">
@endsection

@section('content')
    @include('layouts.shared/page-title', ['sub_title' => 'Orders', 'page_title' => 'Index'])

    <div class="row">
        <div class="col-12 float-right p-3">
            <div class="row pb-1">
                <div class="col-9"></div>
                <div class="col-3">
                    {{-- <button type="button" class="btn btn-primary float-end" data-bs-toggle="modal"
                        data-bs-target="#create-modal">
                        Create Order
                    </button> --}}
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
                                            <th>Order ID</th>
                                            <th>Member Name</th>
                                            <th>Amount</th>
                                            <th>Total Price</th>
                                            <th>Payment Type</th>
                                            <th>Status</th>
                                            <th>Created Date</th>
                                            <th>Last Modified</th>
                                            <th style="width: 10rem">Action</th>
                                        </tr>
                                    </thead>

                                    <tbody>
                                        @foreach ($orders as $order)
                                            <tr class="w-100">
                                                <td style="vertical-align: middle">{{ $order->id }}</td>
                                                <td style="vertical-align: middle">{{ $order->member->username }}</td>
                                                <td style="vertical-align: middle">{{ $order->quantity }}</td>
                                                <td style="vertical-align: middle">{{ $order->total_price }}</td>
                                                <td style="vertical-align: middle">{{ $order->payment_method->name }}</td>
                                                <td style="vertical-align: middle">{{ $order->order_status->name }}</td>
                                                <td style="vertical-align: middle">{{ $order->created_at }}</td>
                                                <td style="vertical-align: middle">{{ $order->updated_at }}</td>
                                                <td style="vertical-align: middle;">
                                                    <div class="d-flex flex-wrap gap-2">
                                                        {{-- <button type="button" class="btn btn-light p-1 deleteButton"
                                                            data-order-id="{{ $order->id }}"><i
                                                                class=" ri-delete-bin-line"></i> </button>
                                                        <button type="button" class="btn btn-light p-1 editform"
                                                            data-bs-toggle="modal" data-bs-target="#edit-modal"
                                                            data-order-id="{{ $order->id }}"
                                                            data-order-amount="{{ $order->quantity }}"
                                                            data-order-total-price="{{ $order->total_price }}"
                                                            data-order-method-id="{{ $order->method_id }}"
                                                            data-order-status-id="{{ $order->status_id }}"
                                                            data-order-created-at="{{ $order->created_at }}"
                                                            data-order-updated-at="{{ $order->updated_at }}">
                                                            <i class="ri-edit-2-line"></i>
                                                        </button> --}}
                                                        <a class="btn btn-light p-1"
                                                            href="{{ route('order.show', ['order' => $order->id]) }}" data-bs-toggle="tooltip" title="View Order Details"><i
                                                                class=" ri-eye-line"></i> <span class="d-none d-md-inline-block" >View</span></a>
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

        <!-- Our Modal Contents-->
        {{-- @include('admin.orders.create')
        @include('admin.orders.edit') --}}
    @endsection

    @section('script')
        @vite(['resources/js/pages/datatable.init.js'])
    @endsection

    {{-- @push('script')
        <script>
            $(document).on('click', '.editform', function(event) {
                var button = $(this);

                var orderId = button.attr('data-order-id');
                var orderAmount = button.attr('data-order-amount');
                var orderTotalPrice = button.attr('data-order-total-price');
                var orderMethodId = button.attr('data-order-method-id');
                var orderStatusId = button.attr('data-order-status-id');
                var orderCreatedAt = button.attr('data-order-created-at');
                var orderUpdatedAt = button.attr('data-order-updated-at');

                $('#edit-modal').on('shown.bs.modal', function() {

                    var modal = $(this);

                    modal.find('#id').val(orderId);
                    modal.find('#amount').val(orderAmount);
                    modal.find('#total_price').val(orderTotalPrice);
                    modal.find('#method_id').val(orderMethodId);
                    modal.find('#status_id').val(orderStatusId);
                    modal.find("#created_at").val(orderCreatedAt);
                    modal.find("#updated_at").val(orderUpdatedAt);

                    // Use Laravel Blade syntax to generate the URL
                    var actionUrl = "{{ route('order.update', ['order' => ':orderId']) }}";

                    // Replace the placeholder with the actual order ID
                    actionUrl = actionUrl.replace(':orderId', orderId);

                    // Set the form action dynamically
                    $('#editForm').attr('action', actionUrl);
                });
            });
        </script>
    @endpush --}}

    {{-- @push('script')
        <!--Delete part -->
        <script>
            let ajaxRequestDelete;
            // Attach a click event listener to the delete button
            document.querySelectorAll('.deleteButton').forEach(function(button) {
                button.addEventListener('click', function() {
                    var partnerId = this.getAttribute('data-order-id');

                    //debug
                    // console.log(partnerId);

                    // Use Laravel Blade syntax to generate the URL
                    var actionUrl = "{{ route('order.destroy', ['order' => ':orderId']) }}";

                    // Replace the placeholder with the actual partner ID
                    actionUrl = actionUrl.replace(':orderId', orderId);

                    var url = actionUrl;

                    // Use SweetAlert2 to show a confirmation dialog
                    Swal.fire({
                        title: 'Are you sure?',
                        text: 'You can only restore this order if you have Super Admin privileges!',
                        icon: 'warning',
                        showCancelButton: true,
                        confirmButtonColor: '#3085d6',
                        cancelButtonColor: '#d33',
                        confirmButtonText: 'Yes, Deactivate it!'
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
    @endpush --}}
