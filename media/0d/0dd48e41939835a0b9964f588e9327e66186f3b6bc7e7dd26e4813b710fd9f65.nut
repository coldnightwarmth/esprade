// 絆育成モード（おさらい）
//  GUI表示項目のgetter


//==============
// 絆育成TOP画面

// 絆ポイント累計
function TitleStandAloneControl::osaraiGuiGetKizunaPoint() {
  //  出力
  //    0 ～ 10億-1
  return hs_readEtc(HS_ETC_1_KIZUNA_POINT);
}
// キャラアンロック状態計算
function TitleStandAloneControl::osaraiGuiGetCharUnlockFromValue(_value) {
  //  出力
  //    0人アンロック / 1人 / 2人 / 3人 / 4人
  if (_value >= KIZUNA_POINT_UNLOCK_4_FULL) return 4;
  if (_value >= KIZUNA_POINT_UNLOCK_3     ) return 3;
  if (_value >= KIZUNA_POINT_UNLOCK_2     ) return 2;
  if (_value >= KIZUNA_POINT_UNLOCK_1     ) return 1;
                   return 0;
}
// キャラアンロック状態
function TitleStandAloneControl::osaraiGuiGetCharUnlockStatus() {
  //  出力
  //    0人アンロック / 1人 / 2人 / 3人 / 4人
  return osaraiGuiGetCharUnlockFromValue(osaraiGuiGetKizunaPoint());
}

// 絆表示番号
function TitleStandAloneControl::osaraiGuiGetKizunaDispNum(_stateNum) {
  //  出力
  //    なし / 1～25
  if (hs_readOsarai1HeadParam(_stateNum, OSARAI_HEAD_0_IS_USED)) {
    // データが存在する場合
    local _n = m_osaraiDispNum[_stateNum];
    return _n;  // 0～24 → 表示上の1～25を意味
  } else {
    // データが存在しない場合 [補足] もっと大本でデータ有無をみて一律表示を制御する方法の場合は不要になります（どっちにするかは、お任せします）
    return 25;  // 25 → 表示なしを意味
  }
}
// エリア番号（仮称）
function TitleStandAloneControl::osaraiGuiGetAreaNum(_stateNum) {
  //  入力
  //    ステート番号
  //  出力
  //    なし / 0～66
  return hs_readOsarai1HeadParam(_stateNum, OSARAI_HEAD_6_AREA);
}

function TitleStandAloneControl::osaraiGuiGetAreaAreaNo(_stateNum) {
  //  入力
  //    ステート番号
  //  出力
  //    なし / 0～23
  return getMotionAreaNoFromArea(hs_readOsarai1HeadParam(_stateNum, OSARAI_HEAD_6_AREA));
}
function TitleStandAloneControl::osaraiGuiGetAreaStageNo(_stateNum) {
  //  入力
  //    ステート番号
  //  出力
  //    なし / 0～23
  return getMotionStageNoFromArea(hs_readOsarai1HeadParam(_stateNum, OSARAI_HEAD_6_AREA));
}


// 自機タイプ & カラー4色ずつ
function TitleStandAloneControl::osaraiGuiGetFighterTypeAndColor(_stateNum) {
  //  出力
  //    なし / 0～7
  return hs_readOsarai1HeadParam(_stateNum, OSARAI_HEAD_7_FIGHTER_AND_COLOR);
}
// PLAY SIDE
function TitleStandAloneControl::osaraiGuiGetPlaySide(_stateNum) {
  //  出力
  //    なし / 1p側 / 2p側
  return hs_readOsarai1HeadParam(_stateNum, OSARAI_HEAD_8_PLAY_SIDE);
}


// クリアグレード
function TitleStandAloneControl::osaraiGuiGetClearGrade(_stateNum) {
  //  出力
  //    なし / 銅 / 銀 / 金
  //  motion側
  //    0:なし, 1:銅, 2:銀, 3:金
  if (!hs_readOsarai1HeadParam(_stateNum, OSARAI_HEAD_0_IS_USED)) return ITEM_DROP_RANK_VACANT;     // 未使用の場合、空
  if (!hs_readOsarai1HeadParam(_stateNum, OSARAI_HEAD_5_PLAY_COUNT)) return ITEM_DROP_RANK_VACANT;  // 未プレイの場合、空
  // 以下、使用されていてプレイ済みの場合
  local clear = hs_readOsarai1HeadParam(_stateNum, OSARAI_HEAD_2_CLEAR_COUNT);
  local noBomb = hs_readOsarai1HeadParam(_stateNum, OSARAI_HEAD_4_NO_BOMB_CLEAR_COUNT);
  if (noBomb) return ITEM_DROP_RANK_GOLD;
  if (clear)  return ITEM_DROP_RANK_SILVER;
              return ITEM_DROP_RANK_BRONZE;
}

function TitleStandAloneControl::osaraiGuiGetOmakaseArea() {
  //  出力
  //    0～24
  return hs_readEtc(HS_ETC_3_OSARAI_OMAKASE_IDX);
}


//=================
// 絆育成DETAIL画面

// スコア
function TitleStandAloneControl::osaraiGuiGetScore(_stateNum) {
  //  出力
  //    0～10億-1
  return hs_readOsarai1HeadParam(_stateNum, OSARAI_HEAD_C_SCORE);
}
// 残機
function TitleStandAloneControl::osaraiGuiGetStock(_stateNum) {
  //  出力
  //    0～9カンスト
  return hs_readOsarai1HeadParam(_stateNum, OSARAI_HEAD_A_STOCK);
}
// 残ボム
function TitleStandAloneControl::osaraiGuiGetBomb(_stateNum) {
  //  出力
  //    0～6カンスト
  return hs_readOsarai1HeadParam(_stateNum, OSARAI_HEAD_B_BOMB);
}
// 日時（ミスの瞬間）
function TitleStandAloneControl::osaraiGuiGetMissTimeStamp(_stateNum) {
  //  出力
  //    2018年12月31日23時59分59秒
  //    ※UINT32
  //  ※ステートセーブデータに含まれているものは使えません。それだと処理の流れ上、ストレージへの保存時の日時になるため。
  return hs_readOsarai1HeadParam(_stateNum, OSARAI_HEAD_1_SAVE);
}
// 手ほどきA もらえる絆ポイントA
function TitleStandAloneControl::osaraiGuiGetProcureKizunaPointA(_stateNum, _nowGrade) {
  //  出力
  //    表示なし / 1～100万-1
  // [補足]
  //    _nowGrade を引数にしたのは、クリア前表示用と、クリア時絆ポイント算出用と、両対応のため
  if (_nowGrade == ITEM_DROP_RANK_GOLD) return 0;
  local _area = osaraiGuiGetAreaNum(_stateNum);
  local _v = _area * _area * 100; // 仮 : 1面開幕が0点、3面後半10000点、5ボス44100点、doomが435600点
      // 0なら0、10なら100*100、21なら441*100、44なら1936*100、66なら4356*100
      // 5ボスを11回やればdoom1回に勝てる。doomはレアなので、これくらいでちょうどよさそう
      // 3面後半を5回やれば、5ボス1回に勝てる
  if (!_v) _v = 1;  // 1面開幕は0点でなく点ありにする。バグで0なのか、1面開幕だから0なのか、混乱するので
  return _v;
}
// 手ほどきB もらえる絆ポイントB
function TitleStandAloneControl::osaraiGuiGetProcureKizunaPointB(_stateNum, _nowGrade) {
  //  出力
  //    表示なし / 1～100万-1
  if (_nowGrade == ITEM_DROP_RANK_GOLD)    return 0;
  if (_nowGrade == ITEM_DROP_RANK_SILVER)  return 0;
  local _area = osaraiGuiGetAreaNum(_stateNum);
  local _v = _area * _area * 30;  // ボムるだけで獲得できる。簡単に稼げるのでログインボーナス的にモチベup。
    // ノーボムが難しいものでも、ある程度挑戦したくなる報酬、しかしノーボムできなくても気にしない、くらいの点にする。
    //    Aの20%～50%がよさそう
  if (!_v) _v = 1;  // 1面開幕は0点でなく点ありにする。バグで0なのか、1面開幕だから0なのか、混乱するので
  return _v;
}
// 手ほどき金
function TitleStandAloneControl::osaraiGuiGetProcureKizunaPointGold(_stateNum, _nowGrade) {
  if (_nowGrade == ITEM_DROP_RANK_GOLD)    return 0;
  return osaraiGuiGetProcureKizunaPointA(_stateNum, _nowGrade) + osaraiGuiGetProcureKizunaPointB(_stateNum, _nowGrade);
}
// 手ほどき銀
function TitleStandAloneControl::osaraiGuiGetProcureKizunaPointSilver(_stateNum, _nowGrade) {
  if (_nowGrade == ITEM_DROP_RANK_GOLD)    return 0;
  if (_nowGrade == ITEM_DROP_RANK_SILVER)  return 0;
  return osaraiGuiGetProcureKizunaPointB(_stateNum, _nowGrade);
}

//=================
// 絆ランキング登録

// アケモード到達地点
function TitleStandAloneControl::osaraiRankingRegisterGetReachedScene() {
  //  出力
  //    [仮仕様]  getReachedSceneForRanking() のコード体系そのまま
  //      [参考] [old情報] : なし / 0～66 / 1周クリア / 表2周クリア / 裏2周クリア
  return ::g_systemdata.get_value(SystemDataValueIndex.WORK_HISTORY).get_data(HISTORY.REACHED_SCENE_A);
}
// 絆育成開始回数
function TitleStandAloneControl::osaraiRankingRegisterGetKizunaStartCount() {
  //  出力
  //    0 ～ 10億-1
  return 0;
}
// 絆のかけら獲得回数
function TitleStandAloneControl::osaraiRankingRegisterGetKizunaPieceCount() {
  //  出力
  //    0 ～ 100万-1 [補足] ネットランキングの付帯情報の桁数制限のため、桁数を減らしてカンストとします
//モーションにあわせて、桁を一つ減らします
  local _v = 0;
  local _max = (100 * 10000) - 1;
  if (_v > _max) _v = _max;
  return _v;
}
// アケモードボス撃破数累計
function TitleStandAloneControl::osaraiRankingRegisterGetBossDefeatCount() {
  //  出力
  //    0 ～ 100万-1 [補足] ネットランキングの付帯情報の桁数制限のため、桁数を減らしてカンストとします
//モーションにあわせて、桁を一つ減らします
local _v = 0;
  local _max = (100 * 10000) - 1;
  if (_v > _max) _v = _max;
  return _v;
}
// 国情報
function TitleStandAloneControl::osaraiRankingRegisterGetCountry() {
  //  出力
  //    -
  //  TODO いつものランキング登録時の国情報同様の方法で、国情報を取得？ ※ランキング登録用の関数なので
  return 0;
}
// 絆ポイント累計
function TitleStandAloneControl::osaraiRankingRegisterGetKizunaPoint() {
  //  出力
  //    0 ～ 10億-1
  return osaraiGuiGetKizunaPoint();
}



// 絆表示番号
// 生成
// ステートセーブデータから導出し、TitleStandAloneControl のメンバ変数に保持する
// [補足] スロットに絆のかけらが存在しない場合、timestampは0
function TitleStandAloneControl::osaraiGuiCreateKizunaDispNum() {
  printf(("■ osaraiGuiCreateKizunaDispNum ■\n"));
  // 開発用 stateの一覧をdump
  // [補足] 1回以上アケをゲームオーバーまでプレイしてください。でないと何も表示されません。空のデータは表示されないので。
  hs_dumpOsarai1HeadList();

  // ステートセーブデータから、ワークへ
  local _i, _timeStamp;
  for (_i = 0; _i < OSARAI_HEAD_NUM; _i++) {
    _timeStamp = hs_readOsarai1HeadParam(_i, OSARAI_HEAD_1_SAVE);
    m_osaraiTimestampAndStateNum[_i] = [_timeStamp, _i];
  }

  // ログ
//  winPrintf(" ソート前\n");
//  local _stateNum, _dispNum;
//  for (_dispNum = 0; _dispNum < OSARAI_HEAD_NUM; _dispNum++) {
//    _stateNum = m_osaraiTimestampAndStateNum[_dispNum][1];
//    winPrintf(" ステート番号[%2d] 表示番号[%2d] timestamp[%d]\n", _stateNum, _dispNum, _stateNum = m_osaraiTimestampAndStateNum[_dispNum][0]);
//  }

  // 降順ソート (timestampで)
  local _sort_fnc = function(_a, _b) {
    if (_a[0] < _b[0])
      return -1;
    else if (_a[0] > _b[0])
      return 1;
    else
      return 0;
  }
  m_osaraiTimestampAndStateNum.sort(_sort_fnc);
  m_osaraiTimestampAndStateNum.reverse();

  // ログ
//  winPrintf(" ソート後\n");
//  local _stateNum, _dispNum;
//  for (_dispNum = 0; _dispNum < OSARAI_HEAD_NUM; _dispNum++) {
//    _stateNum = m_osaraiTimestampAndStateNum[_dispNum][1];
//    winPrintf(" ステート番号[%2d] 表示番号[%2d] timestamp[%d]\n", _stateNum, _dispNum, _stateNum = m_osaraiTimestampAndStateNum[_dispNum][0]);
//  }

  // ソート結果を、メンバ変数へ
//  winPrintf(" ソート結果を記録\n");
  local _stateNum, _dispNum;
  for (_dispNum = 0; _dispNum < OSARAI_HEAD_NUM; _dispNum++) {
    _stateNum = m_osaraiTimestampAndStateNum[_dispNum][1];
    m_osaraiDispNum[_stateNum] = _dispNum;
    // ログ
    winPrintf(" ステート番号[%2d] 表示番号[%2d] timestamp[%d]\n", _stateNum, _dispNum, _stateNum = m_osaraiTimestampAndStateNum[_dispNum][0]);
  }
}


function TitleStandAloneControl::osaraiGuiUpdateKakeraNewPlayedNum() {
  m_osarai_kakera_new_num = 0;
  m_osarai_kakera_played_num = 0;
  for (local i = 0; i < OSARAI_HEAD_NUM; i++) {
    if (!hs_readOsarai1HeadParam(i, OSARAI_HEAD_0_IS_USED)) continue;
    if (hs_readOsarai1HeadParam(i, OSARAI_HEAD_5_PLAY_COUNT))
      m_osarai_kakera_played_num++;
    else
      m_osarai_kakera_new_num++;
  }
}


function TitleStandAloneControl::osaraiGuiGetKakeraNewNum() {
  return m_osarai_kakera_new_num;
}

function TitleStandAloneControl::osaraiGuiGetKakeraPlayedNum() {
  return m_osarai_kakera_played_num;
}


//ランキング表示、ベース、おさらい、ルーム
class KizunaRoomRankingViewerBase {
  m_layerBase = null;
  m_motion = null;

  m_title_control = null;

  m_motion_state = null;
  m_motion_no = null;
  m_motion_score = null;

  m_indicator_name = null;

  c_rank_digit_num = 6;
  c_score_digit_num = 9;

  m_entry = null;
  m_page = null;
  m_page_max = null;
  m_cursor = null;
  m_entry_all = null;

  m_motionRsc = null;
  m_fontPath = null;

  constructor(_layer , _layerOverrap) {
    // フォントリソース
    m_motionRsc = Resource();
    m_fontPath = conv_path("font/title_m2shot_font.psb");
    m_motionRsc.load(m_fontPath);
    while (m_motionRsc.loading) wait(0);

    //メニューのレイヤーフォルダーから、スケールドレイヤーで作成します
    m_layerBase = _layer

    m_motion = Motion(m_layerBase);
    if (System.getSpec() == "nx")
      m_motion.chara = "kizuna_ranking_nx";
    else
      m_motion.chara = "kizuna_ranking";
    m_motion.motion = "stand";
    m_motion.visible = true;
    m_motion.progress(1);

    _update_motion_title();

//参照が残らないように弱参照にします
    m_title_control = ::g_emu_task.getStandaloneControl().weakref();

    m_motion_state = [];
    m_motion_no = [];
    m_motion_score = [];

    m_indicator_name = array(RANKING_LIST_MAX, null);

    for (local i=0;i<RANKING_LIST_MAX;i++) {
      local _motion = m_motion.getLayerMotion(format("set%02d_state",i+1));
      m_motion_state.append(_motion);

      local _motion_no_tmp = [];
      local _motion_score_tmp = [];
      for (local j=0;j<c_rank_digit_num;j++) {
        if (_motion) {
          _motion_no_tmp.append(_motion.getLayerMotion(format("rank_%1d",j)));
        } else {
          _motion_no_tmp.append(null);
        }
      }
      for (local j=0;j<c_score_digit_num;j++) {
        if (_motion) {
          _motion_score_tmp.append(_motion.getLayerMotion(format("kizuna_point_%1d",j)));
        } else {
          _motion_score_tmp.append(null);
        }
      }
      m_motion_no.append(_motion_no_tmp);
      m_motion_score.append(_motion_score_tmp);

      local _mot = m_motion.getLayerMotion(format("set%02d_state", i + 1));
      local _l = _mot.getLayerGetter("name_area");
      local x = _l.left - ((_l.shape.right - _l.shape.left) / 2) + 8;
      local y = _l.top - ((_l.shape.bottom - _l.shape.top) / 2) + 7;
      m_indicator_name[i] = IndicatorFitMaxWidth(m_layerBase, m_motionRsc.find(m_fontPath), 350);
      m_indicator_name[i].setCoord(x, y);
      m_indicator_name[i].visible = true;
    }

    m_page = 0;
    m_page_max = 0;
    m_cursor = 0;
    m_entry_all = 0;

//PS4はSDK6以降、決定ボタン変更対応必須
    if (System.getSpec() == "ps4") {
      local _title_prof = ::get_current_title_prof();
      if ( "ps4_decide_button_assign" in _title_prof && _title_prof.ps4_decide_button_assign ) {
        m_motion.setVariable("button_type", ::SystemEtc.IsCircleButtonAssignedDecide() ? 0 : 1);
      }
    }

    system_wait();
  }

  function system_wait() {
    ::util_update_button_motion( m_motion );
    wait();
  }

  function exec() {
    m_page = 0;

    if (_update_ranking() == false) return;

    m_motion.setVariable("cursor",m_cursor + 1);

    local _mot = m_motion.getLayerMotion("l2r2_button");
    local _mot_l = null;
    local _mot_r = null;

    if (_mot) {
      _mot_l = _mot.getLayerMotion("l2_prev");
      _mot_r = _mot.getLayerMotion("r2_next10");
    }

    local _exit = false;
    while (_exit == false) {
      if (::g_input.keyPressed(KEY.UP)) {
        if (m_cursor > 0) {
          m_cursor--;
          ::g_menu_sound.on_move_cursor();
          m_motion.setVariable("cursor",m_cursor + 1);
        }
      } else if (::g_input.keyPressed(KEY.DOWN)) {
        if (m_cursor < RANKING_LIST_MAX - 1 && m_cursor < m_entry.len() - 1) {
          m_cursor++;
          ::g_menu_sound.on_move_cursor();
          m_motion.setVariable("cursor",m_cursor + 1);
        }
      } else if (
 (System.getSpec() != "nx" && ::g_input.keyPressed(KEY.L2)) ||
 (System.getSpec() == "nx" && (::g_input.keyPressed(KEY.L) || ::g_input.keyPressed(KEY.L3))  )
      ) {

        if (m_page > 0) {
          local _skip = 1;

          local _count = 0;
          while (
 (System.getSpec() != "nx" && ::g_input.key(KEY.L2)) ||
 (System.getSpec() == "nx" && (::g_input.key(KEY.L) || ::g_input.key(KEY.L3))  )
          ) {

            if (_count == 0) {
              ::g_menu_sound.on_long_press();
              if (_mot_l) _mot_l.setVariable("state", 3);
            }
            _count++;
            if (_count > 30) {
              _skip = 10;
              break;
            }
            system_wait();
          }
          if (_mot_l) _mot_l.setVariable("state", 2);
          ::g_menu_sound._stop_se(SE_ID_TABLE.LONG_PRESS);
          ::g_menu_sound.on_decide();

          if (_skip > m_page) _skip = m_page;
          m_page -= _skip;
          if (_update_ranking() == false) return;
          m_cursor = 0;
          m_motion.setVariable("cursor",m_cursor + 1);
        }
      } else if (
 (System.getSpec() != "nx" && ::g_input.keyPressed(KEY.R2)) ||
 (System.getSpec() == "nx" && (::g_input.keyPressed(KEY.R) || ::g_input.keyPressed(KEY.R3))  )
      ) {

        if (m_page < m_page_max) {
          local _skip = 1;
          local _count = 0;
          while (
 (System.getSpec() != "nx" && ::g_input.key(KEY.R2)) ||
 (System.getSpec() == "nx" && (::g_input.key(KEY.R) || ::g_input.key(KEY.R3))  )
          ) {

            if (_count == 0) {
              ::g_menu_sound.on_long_press();
              if (_mot_r) _mot_r.setVariable("state", 3);
            }
            _count++;
            if (_count > 30) {
              _skip = 10;
              break;
            }
            system_wait();
          }
          if (_mot_r) _mot_r.setVariable("state", 2);
          ::g_menu_sound._stop_se(SE_ID_TABLE.LONG_PRESS);
          ::g_menu_sound.on_decide();

          if (_skip > m_page_max - m_page) _skip = m_page_max - m_page;
          m_page += _skip;
          if (_update_ranking() == false) return;
          m_cursor = 0;
          m_motion.setVariable("cursor",m_cursor + 1);
        }
      } else if (::g_input.keyPressed(KEY.X)) {
        ::g_menu_sound.on_decide();
//自分の順位へ
        if (_gotoMine() == false) return;
      } else if (::g_input.keyPressed(KEY.B)) {
        _exit = true;
        ::g_menu_sound.on_back();
      }
      system_wait();
    }
  }

  function _gotoMine() {
//自分の順位へ行く前にネットワークチェック
    if (!ranking_is_network_ok_with_sign_in()) return true;

    local _ret = _getRankingMine();
    if (_ret) {
      local _entry = _ret[0];
      local _rank = _entry.m_ranking_no - 1;
      printf(">>>>>>> my ranking data _rank = %d\n\n",_rank);

      if (System.getSpec() == "nx" && _rank >= 1000) return true;

      if (m_page != _rank / RANKING_LIST_MAX) {
        m_page = _rank / RANKING_LIST_MAX;
        if (_update_ranking() == false) return false;
      }
      m_cursor = _rank - m_page * RANKING_LIST_MAX;
      m_motion.setVariable("cursor",m_cursor + 1);
    } else {
//順位なしならなにもしない
    }

    return true;
  }

  function _setRankName(_num, _name) {
    if (m_indicator_name[_num ]) {
//幅が調整されているかもしれないので、いったんクリアします
      m_indicator_name[_num ].print("");
      m_indicator_name[_num ].setFontScaleX(1.0);

//NXはフォントに未登録の文字を「┼」（四角の中に？で作られた外字）へ変換して表示
      if (System.getSpec() == "nx")
        m_indicator_name[_num].print(SystemEtc.correctID( m_motionRsc.find(m_fontPath), _name, "|¦", "┼" ));
      else
        m_indicator_name[_num].print(_name);
    }
  }

  function _update_ranking() {
    m_entry = _getRanking();
//失敗はfalseを返す
    if (m_entry == false) return false;

    m_entry_all = ::g_ranking_manager.getTotalEntryNum(0);//readEntry直後しか使えない
//printf("m_entry_all = %d\n\n",m_entry_all);

    m_page_max = (m_entry_all == 0) ? 0 : (m_entry_all + 9) / 10 - 1;
//NX 1000位以上が取得できないため 最大ページ99にします
    if (System.getSpec() == "nx" && m_page_max > 99)  m_page_max = 99;

    if (m_page_max == 0) {
      m_motion.setVariable("l2r2_button",3);
    } else {
      if (m_page == 0) 
        m_motion.setVariable("l2r2_button",1);
      else if (m_page == m_page_max) 
        m_motion.setVariable("l2r2_button",2);
      else
        m_motion.setVariable("l2r2_button",0);
    }

        if (typeof m_entry == "array" && 0 < m_entry.len()) {
          foreach (_no , _e in m_entry) {
            printf("ranking(%2d) %8d : %s\n",_no, _e.m_score, _e.m_player_name);

            local _mot = m_motion_state[_no];
            if(_mot) {
              _mot.setVariable("no_record", 0);

              local _stage = 0;
              if ("1" in _e.m_columns) _stage = _e.m_columns["1"].tointeger();
              _mot.setVariable("stage", _stage);
            }

            local _array = ::g_emu_task.splitNumArrayColor2(m_page * 10 + 1 + _no, c_rank_digit_num);
            for (local i=0;i < c_rank_digit_num;i++) {
              local _mot = m_motion_no[_no][i];
              if(_mot) _mot.setVariable("num", _array[i]);
            }

            local _array = ::g_emu_task.splitNumArrayColor2(_e.m_score, c_score_digit_num);
            for (local i=0;i < c_score_digit_num;i++) {
              local _mot = m_motion_score[_no][i];
              if(_mot) _mot.setVariable("num", _array[i]);
            }

            _setRankName(_no, _e.m_player_name);
          }

          for (local i = m_entry.len();i<10;i++) {
            local _mot = m_motion_state[i];
            if(_mot) _mot.setVariable("no_record", 1);
            _setRankName(i, "");
          }
        } else {//レコードなしはnullか？
          m_entry = [];
          for (local i = 0;i<10;i++) {
            local _mot = m_motion_state[i];
            if(_mot) _mot.setVariable("no_record", 1);
            _setRankName(i, "");
          }
        }

    return true;
  }

  function _func_date(_mot,_date) {
    local _ye = _date.slice(0, 4).tointeger();
    local _mo = _date.slice(5, 7).tointeger();
    local _da = _date.slice(8, 10).tointeger();
    local _hr = _date.slice(11, 13).tointeger();
    local _mn = _date.slice(14, 16).tointeger();

    local _motion = _mot.getLayerMotion("date_min_0");
    if (_motion) _motion.setVariable("num",_mn % 10);
    _motion = _mot.getLayerMotion("date_min_1");
    if (_motion) _motion.setVariable("num",_mn / 10);
    _motion = _mot.getLayerMotion("date_hour_0");
    if (_motion) _motion.setVariable("num",_hr % 10);
    _motion = _mot.getLayerMotion("date_hour_1");
    if (_motion) _motion.setVariable("num",_hr / 10);

    _motion = _mot.getLayerMotion("date_year_3");
    if (_motion) _motion.setVariable("num",(_ye / 1000) % 10);
    _motion = _mot.getLayerMotion("date_year_2");
    if (_motion) _motion.setVariable("num",(_ye / 100)  % 10);
    _motion = _mot.getLayerMotion("date_year_1");
    if (_motion) _motion.setVariable("num",(_ye / 10)   % 10);
    _motion = _mot.getLayerMotion("date_year_0");
    if (_motion) _motion.setVariable("num",_ye % 10);

    _motion = _mot.getLayerMotion("date_month_1");
    if (_motion) _motion.setVariable("num",_mo / 10);
    _motion = _mot.getLayerMotion("date_month_0");
    if (_motion) _motion.setVariable("num",_mo % 10);

    _motion = _mot.getLayerMotion("date_day_1");
    if (_motion) _motion.setVariable("num",_da / 10);
    _motion = _mot.getLayerMotion("date_day_0");
    if (_motion) _motion.setVariable("num",_da % 10);
  }
}

class KizunaRankingViewer extends KizunaRoomRankingViewerBase {
  function _update_motion_title() {
   m_motion.setVariable("ranking_title",0);
  }

  function _getRankingMine() {
    return m_title_control.OsaraiKizunaPointReadRanking(LEADERBOARD_PLAYER_FILTER_MINE, 1, 1);
  }

  function _getRanking() {
    return m_title_control.OsaraiKizunaPointReadRanking(LEADERBOARD_PLAYER_FILTER_ALL,m_page * 10 + 1, 10);
  }
}

class RoomRankingViewer extends KizunaRoomRankingViewerBase {
  function _update_motion_title() {
   m_motion.setVariable("ranking_title",1);
  }

  function _getRankingMine() {
    return m_title_control.roomReadRanking(LEADERBOARD_PLAYER_FILTER_MINE, 1, 1);
  }

  function _getRanking() {
    return m_title_control.roomReadRanking(LEADERBOARD_PLAYER_FILTER_ALL,m_page * 10 + 1, 10);
  }
}



