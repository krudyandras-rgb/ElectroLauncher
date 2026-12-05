use freya::{
    animation::{AnimNum, Ease, OnCreation, use_animation},
    prelude::*,
    query::MutationStateData,
    router::RouterContext,
};
use oneclient_auth::MinecraftAccount;

use crate::{
    Route,
    components::{Avatar, Button, Icon, IconType, OverlayPopup, TextInput},
    hooks::{
        AddOfflineAccountKeys, SetDefaultAccountKeys, try_accounts, try_default_account,
        use_account_switcher_open, use_accounts, use_add_offline_account, use_current_account,
        use_dispatch, use_set_default_account,
    },
    i18n::t,
    theme::{colors, rounded, text_size},
    ui::divider,
};

#[derive(PartialEq)]
pub struct AccountSwitcher;

impl Component for AccountSwitcher {
    fn render(&self) -> impl IntoElement {
        let open = use_account_switcher_open();
        let dispatch = use_dispatch();

        if !open {
            return rect().into_element();
        }

        OverlayPopup::new()
            .position(Position::new_global().top(72.).right(40.))
            .on_close(move |()| dispatch.close_account_switcher())
            .child(AccountPanel)
            .into_element()
    }
}

#[derive(PartialEq)]
struct AccountPanel;

impl Component for AccountPanel {
    fn render(&self) -> impl IntoElement {
        let accounts_query = use_accounts();
        let current_query = use_current_account();
        let mut show_offline = use_state(|| false);
        let mut offline_username = use_state(String::new);
        let add_offline = use_add_offline_account();
        let set_default = use_set_default_account();

        let default_account = try_default_account(&current_query);
        let default_id = default_account.as_ref().map(|account| account.id);
        let accounts = try_accounts(&accounts_query).unwrap_or_default();
        let offline_error = match &*add_offline.read().state() {
            MutationStateData::Settled { res: Err(error), .. } => Some(error.to_string()),
            _ => None,
        };
        let switcher_dispatch = use_dispatch();

        let intro = use_animation(|conf| {
            conf.on_creation(OnCreation::Run);
            AnimNum::new(0., 1.).time(200).ease(Ease::Out)
        });
        let progress = intro.read().value();

        let mut ordered: Vec<MinecraftAccount> = Vec::new();
        if let Some(account) = default_account.clone() {
            ordered.push(account);
        }
        for account in accounts {
            if Some(account.id) != default_id {
                ordered.push(account);
            }
        }

        let mut rows = rect().vertical().width(Size::fill()).spacing(4.);
        if ordered.is_empty() {
            rows = rows.child(
                label()
                    .text(t("oneclient.components.account_switcher.empty"))
                    .font_size(text_size(13.))
                    .color(colors::fg_secondary()),
            );
        } else {
            for account in ordered {
                let id = account.id;
                rows = rows.child(
                    AccountRow::new(account, Some(id) == default_id)
                        .key(id)
                        .into_element(),
                );
            }
        }

        rect()
            .vertical()
            .width(Size::px(300.))
            .padding(Gaps::new_all(12.))
            .spacing(8.)
            .opacity(progress)
            .margin(Gaps::new((1.0 - progress) * -8.0, 0., 0., 0.))
            .background(colors::page_elevated().with_a(220))
            .backdrop_blur(12.)
            .corner_radius(rounded(12.))
            .border(
                Border::new()
                    .fill(colors::component_border())
                    .width(1.)
                    .alignment(BorderAlignment::Inner),
            )
            .shadow(Shadow::from((
                0.,
                8.,
                32.,
                0.,
                Color::from_argb(120, 0, 0, 0),
            )))
            .child(
                rect()
                    .horizontal()
                    .width(Size::fill())
                    .cross_align(Alignment::Center)
                    .spacing(6.)
                    .child(BackToControlCenter)
                    .child(
                        label()
                            .text(t("oneclient.components.account_switcher.title"))
                            .font_size(text_size(18.))
                            .font_weight(FontWeight::MEDIUM)
                            .a11y_role(AccessibilityRole::TitleBar),
                    ),
            )
            .child(divider())
            .child(rows)
            .child(divider())
            .child(Footer {
                open_offline: show_offline,
            })
            .maybe_child(show_offline.read().then(|| {
                OfflineProfileDialog {
                    username: offline_username,
                    error: offline_error,
                    add_offline,
                    set_default,
                    dispatch: switcher_dispatch,
                    open: show_offline,
                }
            }))
    }
}

#[derive(PartialEq)]
struct BackToControlCenter;

impl Component for BackToControlCenter {
    fn render(&self) -> impl IntoElement {
        let dispatch = use_dispatch();
        let mut hovered = use_state(|| false);

        let back = move |_| {
            dispatch.close_account_switcher();
            dispatch.open_control_center();
        };

        rect()
            .width(Size::px(28.))
            .height(Size::px(28.))
            .center()
            .corner_radius(rounded(8.))
            .background(Color::RED.with_a(0))
            .maybe(*hovered.read(), |el| {
                el.background(colors::ghost_overlay_hover())
            })
            .cursor(CursorIcon::Pointer)
            .a11y_role(AccessibilityRole::Button)
            .a11y_alt(t("oneclient.components.account_switcher.back"))
            .on_pointer_enter(move |_| hovered.set(true))
            .on_pointer_leave(move |_| hovered.set(false))
            .on_press(back)
            .child(
                Icon::new(IconType::ArrowLeft)
                    .size(18.)
                    .color(colors::fg_secondary()),
            )
    }
}

struct AccountRow {
    account: MinecraftAccount,
    active: bool,
    key: DiffKey,
}

impl PartialEq for AccountRow {
    fn eq(&self, other: &Self) -> bool {
        self.account.id == other.account.id
            && self.account.username == other.account.username
            && self.active == other.active
    }
}

impl KeyExt for AccountRow {
    fn key_mut(&mut self) -> &mut DiffKey {
        &mut self.key
    }
}

impl AccountRow {
    fn new(account: MinecraftAccount, active: bool) -> Self {
        Self {
            account,
            active,
            key: DiffKey::None,
        }
    }
}

impl Component for AccountRow {
    fn render(&self) -> impl IntoElement {
        let id = self.account.id;
        let username = self.account.username.clone();
        let active = self.active;

        let dispatch = use_dispatch();
        let set_default = use_set_default_account();
        let mut hovered = use_state(|| false);

        let switch = move |_| {
            if active {
                return;
            }
            set_default.mutate(SetDefaultAccountKeys { id: Some(id) });
            dispatch.close_account_switcher();
        };

        rect()
            .horizontal()
            .width(Size::fill())
            .content(Content::Flex)
            .cross_align(Alignment::Center)
            .spacing(10.)
            .padding(Gaps::new_all(8.))
            .corner_radius(rounded(8.))
            .maybe(*hovered.read() && !active, |el| {
                el.background(colors::ghost_overlay_hover())
            })
            .cursor((!active).then_some(CursorIcon::Pointer))
            .on_pointer_enter(move |_| hovered.set(true))
            .on_pointer_leave(move |_| hovered.set(false))
            .on_press(switch)
            .child(
                Avatar::new(id.to_string())
                    .width(Size::px(32.))
                    .height(Size::px(32.)),
            )
            .child(
                rect()
                    .vertical()
                    .width(Size::flex(1.0))
                    .child(
                        label()
                            .text(username)
                            .font_size(text_size(14.))
                            .font_weight(FontWeight::MEDIUM)
                            .max_lines(1)
                            .color(colors::fg_primary()),
                    )
                    .maybe(active, |el| {
                        el.child(
                            label()
                                .text(t("oneclient.components.account_switcher.active"))
                                .font_size(text_size(11.))
                                .color(colors::fg_secondary()),
                        )
                    }),
            )
            .maybe(active, |el| {
                el.child(
                    Icon::new(IconType::CheckCircle)
                        .size(18.)
                        .color(colors::success()),
                )
            })
    }
}

struct Footer {
    open_offline: State<bool>,
}

impl PartialEq for Footer {
    fn eq(&self, _other: &Self) -> bool { true }
}

impl Component for Footer {
    fn render(&self) -> impl IntoElement {
        let dispatch = use_dispatch();
        let mut show_offline = self.open_offline;
        let open_accounts = move |_| {
            dispatch.close_account_switcher();
            let _ = RouterContext::get().push(Route::SettingsAccounts {});
        };

        rect()
            .vertical()
            .width(Size::fill())
            .spacing(4.)
            .child(
                Button::new()
                    .ghost()
                    .small()
                    .on_press(move |_| show_offline.set(true))
                    .text("Add or switch to offline profile"),
            )
            .child(
                Button::new()
                    .ghost()
                    .small()
                    .on_press(open_accounts)
                    .child(
                        Icon::new(IconType::Users01)
                            .size(16.)
                            .color(colors::fg_primary()),
                    )
                    .text(t("oneclient.components.account_switcher.manage")),
            )
    }
}

struct OfflineProfileDialog {
    username: State<String>,
    error: Option<String>,
    add_offline: crate::hooks::UseAddOfflineAccount,
    set_default: crate::hooks::UseSetDefaultAccount,
    dispatch: crate::hooks::Actions,
    open: State<bool>,
}

impl PartialEq for OfflineProfileDialog {
    fn eq(&self, _other: &Self) -> bool { true }
}

impl Component for OfflineProfileDialog {
    fn render(&self) -> impl IntoElement {
        let mut open = self.open;
        let username = self.username;
        let mut name_for_create = username;
        let create = self.add_offline.clone();
        let select = self.set_default.clone();
        let dispatch = self.dispatch.clone();
        let on_confirm = move |_| {
            let username = name_for_create.peek().trim().to_string();
            if username.is_empty() { return; }
            let create = create.clone();
            let select = select.clone();
            let dispatch = dispatch.clone();
            spawn_in_window(async move {
                let result = create.mutate_async(AddOfflineAccountKeys { username }).await;
                if let MutationStateData::Settled { res: Ok(account), .. } = &*result.state() {
                    let selected = select.mutate_async(SetDefaultAccountKeys { id: Some(account.id) }).await;
                    if matches!(&*selected.state(), MutationStateData::Settled { res: Ok(()), .. }) {
                        open.set(false);
                        dispatch.close_account_switcher();
                    }
                }
            });
        };
        OverlayPopup::new()
            .on_close(move |()| open.set(false))
            .child(
                rect()
                    .width(Size::window_percent(100.))
                    .height(Size::window_percent(100.))
                    .center()
                    .child(
                        rect()
                            .vertical()
                            .width(Size::px(380.))
                            .max_width(Size::window_percent(90.))
                            .spacing(16.)
                            .padding(Gaps::new_all(20.))
                            .corner_radius(rounded(16.))
                            .background(colors::page_elevated())
                            .border(Border::new().fill(colors::component_border()).width(1.))
                            .child(label().text("Offline profile").font_size(text_size(18.)).color(colors::fg_primary()))
                            .child(label().text("Choose a username for offline single-player and servers that allow offline accounts.").font_size(text_size(12.)).color(colors::fg_secondary()))
                            .child(TextInput::new(username).placeholder("Username"))
                            .maybe_child(self.error.clone().map(|error| label().text(error).font_size(text_size(12.)).color(colors::danger())))
                            .child(
                                rect().horizontal().main_align(Alignment::End).spacing(8.)
                                    .child(Button::new().ghost().on_press(move |_| open.set(false)).text(t("oneclient.common.cancel")))
                                    .child(Button::new().primary().on_press(on_confirm).text("Use offline profile")),
                            ),
                    ),
            )
            .into_element()
    }
}
