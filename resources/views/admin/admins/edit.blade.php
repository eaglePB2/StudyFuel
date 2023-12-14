<!--Modal content -->
<div id="edit-modal" class="modal fade" tabindex="-1" role="dialog" aria-hidden="true">
    <div class="modal-dialog modal-dialog-centered">
        <div class="modal-content">
            <div class="modal-body">
                <div class="auth-brand text-center mt-2 mb-4 position-relative top-0">
                    <span><img src="{{ asset('images/logo.png') }}" height="128px"></span>
                </div>

                <form class="ps-3 pe-3" action="/edit" id="editForm" enctype="multipart/form-data">

                    <!-- Name -->
                    <div class="mb-3">
                        <label for="name" class="form-label">Name:</label>
                        <input class="form-control" type="text" id="name" name="name" required
                            placeholder="Michael Zenaty">
                    </div>

                    <!-- Phone -->
                    <div class="mb-3">
                        <label for="phone" class="form-label">Phone:</label>
                        <input class="form-control" type="tel" id="phone" name="phone" minlength="10"
                            maxlength="11" required placeholder="1234567890">
                    </div>

                    <!-- Email -->
                    <div class="mb-3">
                        <label for="email" class="form-label">Email:</label>
                        <input class="form-control" type="email" id="email" name="email" required
                            placeholder="john.doe@example.com">
                    </div>

                    <!-- Password -->
                    <div class="mb-3">
                        <label for="password" class="form-label">Password:</label>
                        <input class="form-control" type="text" id="password" name="password" required
                            placeholder="StudyfuelAdmin123" value="StudyfuelAdmin123" disabled>
                    </div>

                    <!-- Role ID (Hidden field with default value, adjust the value accordingly) -->
                    <input type="hidden" id="role_id" name="role_id" value="2">

                    {{-- <!-- Role ID (Dropdown for selecting role) -->
                    <div class="mb-3">
                        <label for="role_id" class="form-label">Role:</label>
                        <select class="form-select" id="role_id" name="role_id" required>
                            <!-- Populate the dropdown options dynamically based on your roles -->
                            <option value="1">Role 1</option>
                            <option value="2">Role 2</option>
                            <!-- Add more options as needed -->
                        </select>
                    </div> --}}

                    <!-- Modified (disabled, cannot edit) -->
                    <div class="mb-3">
                        <label for="modified" class="form-label">Last Modified:</label>
                        <input type="text" id="modified" name="modified" class="form-control" disabled>
                    </div>

                    <div class="mb-3 text-center">
                        <button class="btn btn-primary" type="submit">Update</button>
                    </div>

                </form>

            </div>
        </div><!-- /.modal-content -->
    </div><!-- /.modal-dialog -->
</div><!-- /.modal -->

@push('script')
    <script>
        let ajaxRequestEdit;

        $(document).ready(function() {
                    $('#editForm').on('submit', function(e) {
                            e.preventDefault();

                            var form = $(this).serialize() + '&' + tagsString;
                            var url = $(this).attr('action');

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
                                        ajaxRequestEdit = $.ajax({
                                                type: 'POST',
                                                url: url,
                                                data: form,
                                                dataType: 'json',
                                                success: function(response) {
                                                    if (response.success) {
                                                        // Close the loading Swal.fire
                                                        Swal.close();

                                                        // Check if the response contains an error
                                                        if (response.error) {
                                                            // Display an error SweetAlert2 notification
                                                            Swal.fire({
                                                                icon: 'error',
                                                                title: 'Error!',
                                                                text: response
                                                                    .error,
                                                                timer: 5000,
                                                                showCloseButton: true,
                                                            });
                                                        } else {
                                                            // Display a success SweetAlert2 notification
                                                            Swal.fire({
                                                                icon: 'success',
                                                                title: 'Success!',
                                                                text: response
                                                                    .success,
                                                                timer: 5000,
                                                            }).then((result) => {
                                                                // Reload the page
                                                                location.reload();
                                                            });
                                                        }

                                                    },

                                                    error: function(xhr, status, error) {
                                                        // Close the loading Swal.fire
                                                        Swal.close();

                                                        // Handle error and show SweetAlert2 message with all error messages
                                                        const errorMessages = xhr.responseJSON
                                                            .errors;
                                                        const formattedErrorMessages =
                                                            errorMessages ? errorMessages.join(
                                                                '<br>') : 'Unknown error';
                                                        Swal.fire({
                                                            icon: 'error',
                                                            title: 'Error!',
                                                            html: formattedErrorMessages,
                                                            timer: 5000,
                                                            showCloseButton: true,
                                                        });
                                                    }
                                                });
                                        },
                                    });
                            });
                    });
    </script>
@endpush
