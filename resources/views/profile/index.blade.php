@extends('layouts.vertical', ['title' => 'Profile', 'mode' => $mode ?? '', 'demo' => $demo ?? ''])

@section('content')
    <!-- start page title -->
    <div class="row">
        <div class="col-sm-12">
            <div class="profile-bg-picture" style="background-image:url('/images/logo/adminfuel/logo-profile.png');">
                <span class="picture-bg-overlay"></span>
                <!-- overlay -->
            </div>
            <!-- meta -->
            <div class="profile-user-box">
                <div class="row">
                    <div class="col-sm-6">
                        <div class="profile-user-img"><img src="{{ asset(Auth::user()->admin_image) }}" alt="" class="avatar-lg rounded-circle"></div>
                        <div class="">
                            <h4 class="mt-4 fs-17 ellipsis">{{ Auth::user()->name }}</h4>
                            <p class="font-13"> Phone : {{ Auth::user()->phone }}</p>
                            <p class="font-13"> Email : {{ Auth::user()->email }}</p>
                            <p class="font-13"> Role : {{ ucfirst(Auth::user()->role->role_name) }}</p>
                        </div>
                    </div>
                </div>
            </div>
            <!--/ meta -->
        </div>
    </div>
    <!-- end row -->

    <div class="row">
        <div class="col-sm-12">
            <div class="card p-0">
                <div class="card-body p-0">
                    <div class="profile-content">
                        <ul class="nav nav-tabs nav-bordered nav-underline nav-justified gap-0">
                            @if (Auth::user()->isSuperAdmin())
                                <li class="nav-item"><span class="nav-link active">SuperAdmin Profile</span></li>
                            @else
                                <li class="nav-item"><span class="nav-link active">Admin Profile</span></li>
                            @endif
                        </ul>

                        <div class="tab-content m-0 p-4">
                            <!-- settings -->
                            <div id="edit-profile" class="tab-pane active">
                                <div class="user-profile-content">
                                    <div class="card p-2">
                                        <h2>
                                            {{ __('Profile Information') }}
                                        </h2>

                                        <p class="mt-1">
                                            {{ __("Update your account's profile information and email address.") }}
                                        </p>
                                        <form id="updateProfile" method="post" action="{{ route('profile.updateprofile') }}" enctype="multipart/form-data">
                                            @csrf
                                            @method('patch')
                                            <div class="row row-cols-1">
                                                <div class="mb-3">
                                                    <label class="form-label" for="email">Email</label>
                                                    <input type="email" value="{{ $admin->email }}" id="email" name="email" class="form-control" disabled>
                                                </div>
                                                <div class="mb-2">
                                                    <label class="form-label" for="name">
                                                        Name</label>
                                                    <input type="text" value="{{ $admin->name }}" id="name" name="name" class="form-control" required>
                                                </div>
                                                <!-- Phone(Owner Phone for contact) -->
                                                <div class="mb-2">
                                                    <label for="phone" class="form-label">Phone:</label>
                                                    <input class="form-control" value="{{ $admin->phone }}" type="tel" id="phone" name="phone" minlength="10" maxlength="11" required placeholder="0123456789">
                                                </div>
                                                <!-- Image -->
                                                <div class="mb-3">
                                                    <label for="image" class="form-label">Admin Image:</label>
                                                    <img id="admin_image_preview" src="{{ asset($admin->admin_image) }}" alt="preview image" style="max-width: 100px; max-height: 100px;" class="d-flex mx-auto mb-1">
                                                    <input class="form-control" type="file" id="admin_image" name="admin_image">
                                                    <small class="form-text text-dark">*Image size should not more than 2 MB</small>
                                                    <br><small class="form-text text-dark">*Square size image is more suitable.</small>
                                                </div>
                                            </div>
                                            <button class="btn btn-primary" type="submit"><i class="ri-save-line me-1 fs-16 lh-1"></i>Save</button>
                                        </form>
                                    </div>
                                    <div id="updatePasswordSection" class="card p-2">
                                        <h2>
                                            {{ __('Update Password') }}
                                        </h2>

                                        <p class="mt-1">
                                            {{ __('Ensure your account is using a long, random password to stay secure.') }}
                                        </p>
                                        <form id="updatePassword" method="post" action="{{ route('profile.updatepassword') }}">
                                            @csrf
                                            @method('put')
                                            <div class="mb-3">
                                                <label class="form-label" for="current_password">Current Password</label>
                                                <input type="password" placeholder="Enter your current password here" id="current_password" name="current_password" class="form-control" minlength="8"required>
                                            </div>
                                            <div class="mb-3">
                                                <label class="form-label" for="password">New Password</label>
                                                <input type="password" placeholder="Enter your new password here" id="password" name="password" class="form-control" minlength="8" required>
                                                <small class="text-dark">*Password must be at least 8 characters long.</small><br>
                                                <small class="text-dark">*New password cannot be the same as old password.</small>
                                            </div>
                                            <div class="mb-3">
                                                <label class="form-label" for="password_confirmation">Confirm Password</label>
                                                <input type="password" placeholder="Re-enter your new password here" id="password_confirmation" name="password_confirmation" class="form-control" minlength="8" required>
                                            </div>
                                            <button class="btn btn-primary" type="submit"><i class="ri-save-line me-1 fs-16 lh-1"></i>Save</button>
                                        </form>
                                    </div>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </div>
    <!-- end page title -->
    </div>
    <!-- end row -->
@endsection

@push('script')
    <script>
        $(document).ready(function() {
            $('#updateProfile').submit(function(e) {
                e.preventDefault();
                Swal.fire({
                    title: 'Are you sure?',
                    text: "You want to update your name?",
                    icon: 'warning',
                    showCancelButton: true,
                    confirmButtonColor: '#556ee6',
                    cancelButtonColor: '#f46a6a',
                    confirmButtonText: 'Yes, update it!'
                }).then((result) => {
                    if (result.isConfirmed) {
                        // If confirmed, submit the form
                        $(this).unbind('submit').submit();
                    }
                });
            });

            $('#updatePassword').submit(function(e) {
                e.preventDefault();
                Swal.fire({
                    title: 'Are you sure?',
                    text: "You want to update your password?",
                    icon: 'warning',
                    showCancelButton: true,
                    confirmButtonColor: '#556ee6',
                    cancelButtonColor: '#f46a6a',
                    confirmButtonText: 'Yes, update it!'
                }).then((result) => {
                    if (result.isConfirmed) {
                        // If confirmed, submit the form
                        $(this).unbind('submit').submit();
                    }
                });
            });
        });
    </script>
@endpush

@push('script')
    <script>
        admin_image.onchange = evt => {
            const [file] = admin_image.files
            if (file) {
                admin_image_preview.src = URL.createObjectURL(file)
            }
        }
    </script>
@endpush

@if (session('showAlert'))
    @push('script')
        <script>
            // Function to scroll to the update password section and autofocus the input field
            function scrollToUpdatePassword() {
                // Scroll to the update password section
                document.getElementById('updatePasswordSection').scrollIntoView({ behavior: 'smooth', block: 'start' });
                // Focus on the current password input field after a short delay
                setTimeout(function() {
                    document.getElementById('current_password').focus();
                }, 500);
            }

            // Show alert and call the function when the condition is true
            Swal.fire({
                title: 'Please update your password!',
                text: "Your password is default. Please update your password.",
                icon: 'warning',
                showCancelButton: false,
                confirmButtonColor: '#556ee6',
                confirmButtonText: 'OK'
            }).then((result) => {
                if (result.isConfirmed) {
                    scrollToUpdatePassword();
                }
            });
        </script>
    @endpush
@endif

